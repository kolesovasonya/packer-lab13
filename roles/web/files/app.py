from socket import gethostname

from flask import Flask

app = Flask(__name__)


@app.route("/")
def index():
    return f"<h1>Sonya Kolesova, PMI</h1><p>Flask на {gethostname()}</p>"
