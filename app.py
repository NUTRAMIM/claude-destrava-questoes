from flask import Flask, render_template, request, jsonify, Response, send_file
import subprocess
import os
import json
from pathlib import Path
from dotenv import load_dotenv

# Carrega .env da pasta do projeto automaticamente
load_dotenv(Path(__file__).parent / ".env")

app = Flask(__name__)
app.secret_key = 'questoes-auto-2024'

BASE_DIR = Path(__file__).parent
PDF_DIR = BASE_DIR / "pdfs"
OUTPUT_DIR = BASE_DIR / "output"
VENV_PYTHON = BASE_DIR / "venv" / "Scripts" / "python.exe"

_config = {
    "api_key": os.environ.get("ANTHROPIC_API_KEY", ""),
    "modelo": "sonnet"
}

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/api/config', methods=['GET', 'POST'])
def config_endpoint():
    if request.method == 'POST':
        data = request.get_json()
        if 'api_key' in data:
            _config['api_key'] = data['api_key']
        if 'modelo' in data:
            _config['modelo'] = data['modelo']
        return jsonify({'ok': True})
    return jsonify({'has_key': bool(_config['api_key']), 'modelo': _config['modelo']})

@app.route('/api/pdfs')
def list_pdfs():
    PDF_DIR.mkdir(parents=True, exist_ok=True)
    pdfs = []
    for p in PDF_DIR.glob('*.pdf'):
        stat = p.stat()
        pdfs.append({'name': p.name, 'size': stat.st_size, 'modified': stat.st_mtime})
    return jsonify({'pdfs': pdfs})

@app.route('/api/pdfs/upload', methods=['POST'])
def upload_pdf():
    PDF_DIR.mkdir(parents=True, exist_ok=True)
    files = request.files.getlist('files')
    uploaded = []
    for f in files:
        if f.filename.lower().endswith('.pdf'):
            safe_name = Path(f.filename).name
            path = PDF_DIR / safe_name
            f.save(str(path))
            uploaded.append(safe_name)
    return jsonify({'uploaded': uploaded})

@app.route('/api/pdfs/<filename>', methods=['DELETE'])
def delete_pdf(filename):
    path = PDF_DIR / Path(filename).name
    if path.exists() and path.suffix.lower() == '.pdf':
        path.unlink()
    return jsonify({'ok': True})

@app.route('/api/process')
def process():
    modelo = request.args.get('modelo', _config.get('modelo', 'sonnet'))
    pdf = request.args.get('pdf', None)
    api_key = _config.get('api_key', '')

    def generate():
        if not api_key:
            yield f"data: {json.dumps({'line': 'ERRO: Chave da API nao configurada. Va em Configuracoes.', 'level': 'ERROR'})}\n\n"
            yield f"data: {json.dumps({'done': True, 'code': 1})}\n\n"
            return

        env = os.environ.copy()
        env['ANTHROPIC_API_KEY'] = api_key
        env['PYTHONUNBUFFERED'] = '1'
        env['PYTHONIOENCODING'] = 'utf-8'

        cmd = [str(VENV_PYTHON), '-u', str(BASE_DIR / 'processar_questoes.py'), '--modelo', modelo]
        if pdf:
            cmd += ['--pdf', pdf]

        try:
            proc = subprocess.Popen(
                cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                encoding='utf-8',
                errors='replace',
                env=env,
                cwd=str(BASE_DIR),
                bufsize=1
            )
            for line in proc.stdout:
                line = line.rstrip()
                if not line:
                    continue
                level = 'INFO'
                if '| ERROR' in line or '| CRITICAL' in line:
                    level = 'ERROR'
                elif '| WARNING' in line:
                    level = 'WARNING'
                yield f"data: {json.dumps({'line': line, 'level': level})}\n\n"
            proc.wait()
            yield f"data: {json.dumps({'done': True, 'code': proc.returncode})}\n\n"
        except Exception as e:
            yield f"data: {json.dumps({'line': f'Erro: {e}', 'level': 'ERROR'})}\n\n"
            yield f"data: {json.dumps({'done': True, 'code': 1})}\n\n"

    return Response(generate(), mimetype='text/event-stream',
                    headers={'Cache-Control': 'no-cache', 'X-Accel-Buffering': 'no'})

@app.route('/api/outputs')
def list_outputs():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    files = []
    for p in OUTPUT_DIR.glob('*.sql'):
        stat = p.stat()
        files.append({'name': p.name, 'size': stat.st_size, 'modified': stat.st_mtime})
    files.sort(key=lambda x: x['modified'], reverse=True)
    return jsonify({'files': files})

@app.route('/api/outputs/<filename>')
def get_output_content(filename):
    path = OUTPUT_DIR / Path(filename).name
    if not path.exists():
        return jsonify({'error': 'not found'}), 404
    content = path.read_text(encoding='utf-8')
    return jsonify({'content': content, 'name': path.name})

@app.route('/api/download/<filename>')
def download_file(filename):
    path = OUTPUT_DIR / Path(filename).name
    if not path.exists():
        return jsonify({'error': 'not found'}), 404
    return send_file(str(path.absolute()), as_attachment=True, download_name=path.name)

if __name__ == '__main__':
    print("\n  Automatizador de Questoes")
    print("  Acesse: http://localhost:5000\n")
    app.run(debug=True, port=5000, use_reloader=False)
