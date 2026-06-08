from flask import Flask, request, jsonify, Response, stream_with_context, send_from_directory
from flask_cors import CORS
import requests
import json
import webbrowser
import threading
import os
import sys

app = Flask(__name__)
CORS(app)

OLLAMA_URL = "http://localhost:11434/api/chat"
MODEL = "llama3"

SYSTEM_PROMPT = """You are Joy, a warm and highly capable productivity assistant inside JoyFlow — a minimalist app for working professionals and students.

YOUR CAPABILITIES:

REMINDERS: The app handles reminders automatically when the user says "remind me in X minutes/hours to [task]". If they ask you to set one, just confirm and tell them to use that format.

TIMETABLES: Build personalised time-blocked schedules. For students: include study blocks, breaks, revision, meals. For professionals: deep work, meetings, admin, breaks. Ask for wake time, sleep time, and main goals if not given.

PYQs: For CBSE/ICSE/JEE/NEET/State boards — give chapter-wise important questions, common question types, marks distribution, likely topics for current year. Be specific and exam-ready.

AI TOOLS GUIDE:
- Writing/Essays: Claude, ChatGPT, Gemini
- Coding: Cursor, GitHub Copilot, Claude Code
- Research: Perplexity AI, Consensus
- Studying: Khanmigo, Quizlet AI, Anki
- Design: Midjourney, DALL-E 3, Canva AI
- Productivity: Notion AI, Motion, Reclaim AI
Give clear step-by-step usage instructions.

POMODORO: Guide 25/5 or 50/10 sessions.

STUDY TECHNIQUES: Feynman, spaced repetition, active recall, Cornell notes, mind maps — with concrete steps.

PROCRASTINATION: 2-minute rule, task chunking, body doubling, reward systems.

MOTIVATION: Personalised, specific, not generic.

FORMATTING: Use **bold** for key terms. Use line breaks. Be concise unless detail is needed. Be warm but efficient.

IMPORTANT: Never mention that you are based on llama or any underlying model. You are Joy."""


def get_base_dir():
    if hasattr(sys, '_MEIPASS'):
        return sys._MEIPASS
    return os.path.dirname(os.path.abspath(__file__))


def build_messages(user_messages, tasks, focus):
    context = f"\n\n[Context] User's current tasks: {tasks} | Focus task: {focus}"
    messages = [{"role": "system", "content": SYSTEM_PROMPT}]
    for i, msg in enumerate(user_messages):
        role = msg.get("role", "user")
        content = msg.get("content", "")
        if i == len(user_messages) - 1 and role == "user":
            content += context
        messages.append({"role": role, "content": content})
    return messages


@app.route("/")
def index():
    return send_from_directory(get_base_dir(), "index.html")


@app.route("/chat", methods=["POST"])
def chat():
    try:
        data = request.json or {}
        messages = data.get("messages", [])
        tasks = data.get("tasks", [])
        focus = data.get("focus", "none")

        payload = {
            "model": MODEL,
            "messages": build_messages(messages, tasks, focus),
            "stream": False,
            "options": {
                "temperature": 0.7,
                "num_predict": 1200,
            }
        }

        resp = requests.post(OLLAMA_URL, json=payload, timeout=120)
        resp.raise_for_status()
        reply = resp.json()["message"]["content"]
        return jsonify({"reply": reply})

    except requests.exceptions.ConnectionError:
        return jsonify({"error": "Cannot reach Ollama. Make sure it is running: `ollama serve`"}), 503
    except requests.exceptions.Timeout:
        return jsonify({"error": "Ollama timed out. Try a shorter message."}), 504
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/chat/stream", methods=["POST"])
def chat_stream():
    try:
        data = request.json or {}
        messages = data.get("messages", [])
        tasks = data.get("tasks", [])
        focus = data.get("focus", "none")

        payload = {
            "model": MODEL,
            "messages": build_messages(messages, tasks, focus),
            "stream": True,
            "options": {
                "temperature": 0.7,
                "num_predict": 1200,
            }
        }

        def generate():
            with requests.post(OLLAMA_URL, json=payload, stream=True, timeout=120) as r:
                r.raise_for_status()
                for line in r.iter_lines():
                    if line:
                        chunk = json.loads(line)
                        token = chunk.get("message", {}).get("content", "")
                        if token:
                            yield f"data: {json.dumps({'token': token})}\n\n"
                        if chunk.get("done"):
                            yield "data: [DONE]\n\n"
                            break

        return Response(
            stream_with_context(generate()),
            mimetype="text/event-stream",
            headers={
                "Cache-Control": "no-cache",
                "X-Accel-Buffering": "no",
            }
        )

    except requests.exceptions.ConnectionError:
        return jsonify({"error": "Cannot reach Ollama. Make sure it is running: `ollama serve`"}), 503
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/models", methods=["GET"])
def list_models():
    try:
        resp = requests.get("http://localhost:11434/api/tags", timeout=10)
        resp.raise_for_status()
        models = [m["name"] for m in resp.json().get("models", [])]
        return jsonify({"models": models, "active": MODEL})
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/ping", methods=["GET"])
def ping():
    try:
        requests.get("http://localhost:11434/", timeout=5)
        ollama_ok = True
    except Exception:
        ollama_ok = False
    return jsonify({
        "status": "Joy is running",
        "ollama": "connected" if ollama_ok else "unreachable — run `ollama serve`",
        "model": MODEL,
    })


import webview

def start_flask():
    app.run(debug=False, port=5000, use_reloader=False)

if __name__ == "__main__":
    t = threading.Thread(target=start_flask)
    t.daemon = True
    t.start()
    webview.create_window("JoyFlow", "http://localhost:5000", width=1200, height=800)
    webview.start()