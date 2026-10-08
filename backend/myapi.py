import os
import logging
from flask import Flask, jsonify, request
from flask_mysqldb import MySQL
from flask_cors import CORS

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

# Configure logging
logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Enable CORS for all domains and routes
CORS(app, resources={r"/*": {"origins": "*"}})

# Configure MySQL via environment variables with safe defaults/fallbacks
app.config['MYSQL_USER'] = os.environ.get('DB_USERNAME', os.environ.get('MYSQL_USER', '_USER_'))
app.config['MYSQL_PASSWORD'] = os.environ.get('DB_PASSWORD', os.environ.get('MYSQL_PASSWORD', '_PASSWORD_'))
app.config['MYSQL_HOST'] = os.environ.get('DB_HOST', os.environ.get('MYSQL_HOST', 'localhost'))
app.config['MYSQL_DB'] = os.environ.get('DB_NAME', os.environ.get('MYSQL_DB', 'myapp'))
app.config['MYSQL_PORT'] = int(os.environ.get('DB_PORT', os.environ.get('MYSQL_PORT', 3306)))

mysql = MySQL(app)


def validate_person_payload(data):
    """Valida o payload enviado para criação ou atualização de pessoa."""
    if not data or not isinstance(data, dict):
        return "Corpo da requisição deve ser um objeto JSON válido."

    name = data.get('name')
    age = data.get('age')
    cell_phone = data.get('cell_phone')

    if not name or not str(name).strip():
        return "O campo 'name' é obrigatório e não pode ser vazio."

    if len(str(name).strip()) > 100:
        return "O campo 'name' não pode exceder 100 caracteres."

    if age is None:
        return "O campo 'age' é obrigatório."

    try:
        age_int = int(age)
        if age_int < 0 or age_int > 150:
            return "O campo 'age' deve ser um número inteiro entre 0 e 150."
    except (ValueError, TypeError):
        return "O campo 'age' deve ser um número inteiro válido."

    if not cell_phone or not str(cell_phone).strip():
        return "O campo 'cell_phone' é obrigatório e não pode ser vazio."

    if len(str(cell_phone).strip()) > 20:
        return "O campo 'cell_phone' não pode exceder 20 caracteres."

    return None


# Healthcheck endpoint
@app.route('/health', methods=['GET'])
def health_check():
    db_status = "ok"
    try:
        conn = mysql.connection
        if conn:
            cursor = conn.cursor()
            cursor.execute("SELECT 1")
            cursor.close()
        else:
            db_status = "unavailable"
    except Exception as err:
        logger.warning(f"Healthcheck: erro ao conectar ao banco: {err}")
        db_status = "unavailable"

    is_healthy = db_status == "ok"
    return jsonify({
        'status': 'healthy' if is_healthy else 'degraded',
        'database': db_status
    }), 200 if is_healthy else 503


# Create a new person (C in CRUD)
@app.route('/people', methods=['POST'])
def create_person():
    data = request.get_json(silent=True)
    validation_error = validate_person_payload(data)
    if validation_error:
        return jsonify({'error': validation_error}), 400

    name = data['name'].strip()
    age = int(data['age'])
    cell_phone = data['cell_phone'].strip()

    conn = None
    cursor = None
    try:
        conn = mysql.connection
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO People (name, age, cell_phone) VALUES (%s, %s, %s)",
            (name, age, cell_phone)
        )
        conn.commit()
        new_id = cursor.lastrowid
        return jsonify({'message': 'Person added successfully!', 'id': new_id}), 201
    except Exception as err:
        if conn:
            conn.rollback()
        logger.error(f"Erro ao inserir pessoa no banco: {err}", exc_info=True)
        return jsonify({'error': 'Erro interno ao salvar no banco de dados.'}), 500
    finally:
        if cursor:
            cursor.close()


# Retrieve all people (R in CRUD)
@app.route('/people', methods=['GET'])
def get_people():
    cursor = None
    try:
        conn = mysql.connection
        cursor = conn.cursor()
        cursor.execute("SELECT id, name, age, cell_phone FROM People ORDER BY id DESC")
        rows = cursor.fetchall()

        people = [
            {'id': row[0], 'name': row[1], 'age': row[2], 'cell_phone': row[3]}
            for row in rows
        ]
        return jsonify(people), 200
    except Exception as err:
        logger.error(f"Erro ao listar pessoas: {err}", exc_info=True)
        return jsonify({'error': 'Erro interno ao consultar o banco de dados.'}), 500
    finally:
        if cursor:
            cursor.close()


# Retrieve a single person by ID (R in CRUD)
@app.route('/people/<int:id>', methods=['GET'])
def get_person(id):
    cursor = None
    try:
        conn = mysql.connection
        cursor = conn.cursor()
        cursor.execute("SELECT id, name, age, cell_phone FROM People WHERE id = %s", (id,))
        row = cursor.fetchone()

        if row:
            person = {'id': row[0], 'name': row[1], 'age': row[2], 'cell_phone': row[3]}
            return jsonify(person), 200
        else:
            return jsonify({'message': 'Person not found'}), 404
    except Exception as err:
        logger.error(f"Erro ao buscar pessoa ID {id}: {err}", exc_info=True)
        return jsonify({'error': 'Erro interno ao consultar o banco de dados.'}), 500
    finally:
        if cursor:
            cursor.close()


# Update a person's details (U in CRUD)
@app.route('/people/<int:id>', methods=['PUT'])
def update_person(id):
    data = request.get_json(silent=True)
    validation_error = validate_person_payload(data)
    if validation_error:
        return jsonify({'error': validation_error}), 400

    name = data['name'].strip()
    age = int(data['age'])
    cell_phone = data['cell_phone'].strip()

    conn = None
    cursor = None
    try:
        conn = mysql.connection
        cursor = conn.cursor()

        # Check if record exists
        cursor.execute("SELECT id FROM People WHERE id = %s", (id,))
        if not cursor.fetchone():
            return jsonify({'message': 'Person not found'}), 404

        cursor.execute(
            "UPDATE People SET name = %s, age = %s, cell_phone = %s WHERE id = %s",
            (name, age, cell_phone, id)
        )
        conn.commit()
        return jsonify({'message': 'Person updated successfully!'}), 200
    except Exception as err:
        if conn:
            conn.rollback()
        logger.error(f"Erro ao atualizar pessoa ID {id}: {err}", exc_info=True)
        return jsonify({'error': 'Erro interno ao atualizar no banco de dados.'}), 500
    finally:
        if cursor:
            cursor.close()


# Delete a person (D in CRUD)
@app.route('/people/<int:id>', methods=['DELETE'])
def delete_person(id):
    conn = None
    cursor = None
    try:
        conn = mysql.connection
        cursor = conn.cursor()

        cursor.execute("SELECT id FROM People WHERE id = %s", (id,))
        if not cursor.fetchone():
            return jsonify({'message': 'Person not found'}), 404

        cursor.execute("DELETE FROM People WHERE id = %s", (id,))
        conn.commit()
        return jsonify({'message': 'Person deleted successfully!'}), 200
    except Exception as err:
        if conn:
            conn.rollback()
        logger.error(f"Erro ao deletar pessoa ID {id}: {err}", exc_info=True)
        return jsonify({'error': 'Erro interno ao excluir no banco de dados.'}), 500
    finally:
        if cursor:
            cursor.close()


# Run locally for development
if __name__ == '__main__':
    host = os.environ.get('FLASK_HOST', '0.0.0.0')
    port = int(os.environ.get('FLASK_PORT', 5000))
    debug = os.environ.get('FLASK_DEBUG', 'false').lower() in ('true', '1', 't')
    app.run(host=host, port=port, debug=debug)