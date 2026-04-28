import json
import os
from functools import lru_cache

import boto3
import psycopg
import pymysql
from flask import Flask, jsonify

app = Flask(__name__)


@lru_cache
def load_db_config():
    secret_arn = os.environ.get("DB_SECRET_ARN")
    region = os.environ.get("AWS_REGION") or os.environ.get("AWS_DEFAULT_REGION")
    default_engine = os.environ.get("DB_ENGINE", "mysql")
    default_name = os.environ.get("DB_NAME")
    default_port = int(os.environ.get("DB_PORT", "5432" if default_engine == "postgres" else "3306"))
    default_host = os.environ.get("DB_HOST")
    default_user = os.environ.get("DB_USER")
    default_password = os.environ.get("DB_PASS")

    if secret_arn:
        client = boto3.session.Session(region_name=region).client("secretsmanager")
        secret_value = client.get_secret_value(SecretId=secret_arn)["SecretString"]
        payload = json.loads(secret_value)

        return {
            "database": payload.get("dbname") or default_name,
            "engine": payload.get("engine", default_engine),
            "host": payload.get("host") or default_host,
            "password": payload.get("password") or default_password,
            "port": int(payload.get("port", default_port)),
            "user": payload.get("username") or payload.get("user") or default_user,
        }

    return {
        "database": default_name,
        "engine": default_engine,
        "host": default_host,
        "password": default_password,
        "port": default_port,
        "user": default_user,
    }


def get_connection():
    config = load_db_config()

    if config["engine"] == "postgres":
        return psycopg.connect(
            connect_timeout=5,
            dbname=config["database"],
            host=config["host"],
            password=config["password"],
            port=config["port"],
            user=config["user"],
        )

    return pymysql.connect(
        connect_timeout=5,
        database=config["database"],
        host=config["host"],
        password=config["password"],
        port=config["port"],
        user=config["user"],
    )


@app.route("/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.route("/")
def home():
    try:
        conn = get_connection()
        with conn.cursor() as cursor:
            cursor.execute("SELECT 1")
            result = cursor.fetchone()
        conn.close()

        return jsonify(
            {
                "message": "Connected to RDS successfully!",
                "result": result,
            }
        ), 200
    except Exception as exc:
        return jsonify({"error": str(exc), "message": "DB connection failed"}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
