# Local AI tutor setup

Siksha Sarathi uses a locally installed Ollama language model for its student
tutor. This is separate from the Ridge paper-score prediction model and the
deterministic recommendation engine. The tutor does not call Gemini or another
cloud generation service. The application sends requests to
`http://127.0.0.1:11434/api/chat` using Python's standard HTTP library.

## Install and configure

See the official Linux instructions at https://docs.ollama.com/linux.
Install Ollama on the same computer as Flask, then configure its systemd
service to run in local-only mode. Use a named drop-in file to preserve the
original service definition:

```bash
curl -fsSL https://ollama.com/install.sh | sh
sudo mkdir -p /etc/systemd/system/ollama.service.d
sudo tee /etc/systemd/system/ollama.service.d/local-only.conf >/dev/null <<'CONF'
[Service]
Environment="OLLAMA_NO_CLOUD=1"
Environment="OLLAMA_HOST=127.0.0.1:11434"
Environment="OLLAMA_NUM_PARALLEL=1"
Environment="OLLAMA_MAX_LOADED_MODELS=1"
CONF
sudo systemctl daemon-reload
sudo systemctl restart ollama
ollama pull qwen2.5:1.5b
ollama run qwen2.5:1.5b "Explain Ohm's law in two sentences."
```

Model downloads require internet access. Local inference does not require
an API key or an internet connection after the model is installed.
See https://docs.ollama.com/faq for local-only mode and server configuration.

In the project root's existing private .env file, remove any obsolete Gemini
settings and add (or update):

```dotenv
OLLAMA_ENABLED=true
OLLAMA_MODEL=qwen2.5:1.5b
```

Restart Flask. No database migration or Python package installation is needed.
The default model is qwen2.5:1.5b. The alternate supported local tags are
qwen2.5:0.5b and qwen2.5:3b; install the selected tag first using
`ollama pull`. The smaller model may be more practical on low-memory machines.
Do not expose the Ollama server publicly. The tutor uses two CPU threads,
a 3072-token context window, up to 128 generated tokens and a 180-second socket
timeout. Memory and latency depend on the machine, available memory, input,
and quantization. This baseline is intended for a local demonstration rather
than many simultaneous students.

## Verify

1. Start MySQL, Flask, and the React frontend normally.
2. Sign in as a demo student and ask a Science question.
3. Confirm **Local AI response** (not **Rule-based offline helper**) appears.
4. Disconnect internet temporarily and repeat the question. Keep localhost
   services running.
5. Stop Ollama and test a supported fallback question, then restart Ollama.
   The app must label the fallback honestly.
6. Run the existing backend tests and frontend lint/build.

Student notes are filtered using the same class and student visibility rules as
the Learning Materials portal. Provided school context is treated as reference
data. The local LLM can still make mistakes or ignore instructions: teachers
should verify answers; the source chips indicate context supplied, not verified
citations or proof that the model used a resource. The limited rule-based
helper is not a generative AI model. The pre-trained LLM was not trained from
scratch for this project.

Model reference: https://ollama.com/library/qwen2.5:1.5b
