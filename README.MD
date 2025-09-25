![Jac](https://img.shields.io/badge/Jac-0.8.x-7A1FA2)
![byLLM](https://img.shields.io/badge/byLLM-Gemini-34A853?logo=google)
![FastAPI](https://img.shields.io/badge/FastAPI-API-009688?logo=fastapi)
![Railway](https://img.shields.io/badge/Deployed_on-Railway-0B0D0E?logo=railway)

# Assignment 02: AI-Enhanced Gameplay (`by llm()`) 

This project demonstrates enhancing a Jac "guessing game" by delegating functions to a Large Language Model (LLM) using the `by llm()` feature. The Jac compiler/runtime handles the communication with the LLM and maps the responses to pre-defined types.

  - `coach(secret, guess) -> Hint by llm()`: Returns a typed `enum` (`HIGHER | LOWER | CORRECT`).
  - `explain(secret, guess, hint) -> str by llm()`: Provides a brief explanation as a string.

The key idea is using **types, not prompts**, to get structured responses from the LLM.

-----

##  Project Structure

```bash
assignment-02-ai-game-llm/
├─ main.jac             # Game logic + LLM functions (`by llm()`)
├─ app.py               # FastAPI adapter → runs `jac run main.jac`
├─ requirements.txt     # jaclang, byllm, fastapi, uvicorn
├─ .gitignore
└─ docs/
   └─ screenshots/
```

-----

##  Live Demo

After deployment, your service will be live at:
**Service URL:** `https://<your-app>.up.railway.app`

  - `GET /` — Health check
  - `GET /run` — Runs the Jac game and returns the output

### Sample `/run` Response (varies)

```json
{
  "returncode": 0,
  "stdout": "Secret: 57 Guess: 72\nJudge (truth): LOWER\nAI coach (by llm): LOWER\nWhy: ...\n",
  "stderr": ""
}
```

-----

## ⚙️ How to Run Locally

### Prerequisites

  * **Python 3.12**
  * **Jac** (`jaclang`) and **byLLM**
  * A free **Gemini API key** from [Google AI Studio](https://aistudio.google.com/app/apikey)

### Step-by-Step Guide

1.  **Create and activate a virtual environment:**
    ```bash
    python3.12 -m venv .venv
    source .venv/bin/activate
    ```
2.  **Install dependencies:**
    ```bash
    python -m pip install -U pip -r requirements.txt
    ```
3.  **Configure your Gemini API key:**
    ```bash
    export GEMINI_API_KEY="xxxxxxxxxxxxxxxxxxxx"
    # Optional: configure model and provider
    export BYLLM_MODEL="gemini-1.5-flash"
    export BYLLM_PROVIDER="gemini"
    ```
4.  **Run the Jac program:**
    ```bash
    jac run main.jac
    ```
5.  **Start the web API:**
    ```bash
    uvicorn app:app --host 0.0.0.0 --port 8000
    ```
    Then, open [http://localhost:8000/](https://www.google.com/search?q=http://localhost:8000/) and [http://localhost:8000/run](https://www.google.com/search?q=http://localhost:8000/run) in your browser.

-----

##  How to Deploy to Railway

1.  Push this repository to GitHub.
2.  In **Railway**, create a **New Project** and select **Deploy from GitHub**.
3.  In the **Service** → **Settings** → **Variables** tab, add your API keys as environment variables:
    ```ini
    GEMINI_API_KEY = <your key>
    # Optional
    BYLLM_MODEL = gemini-1.5-flash
    BYLLM_PROVIDER = gemini
    ```
4.  If prompted for a **Start command**, use:
    ```bash
    uvicorn app:app --host 0.0.0.0 --port $PORT
    ```
5.  After deployment, go to **Service** → **Settings** → **Generate Domain** and test your endpoints.

-----

##  API Reference

  * **GET /**
    Returns `{ "ok": true, "service": "jac-ai-game" }`.
  * **GET /run**
    Runs `jac run main.jac` and returns a JSON object with:
      - `returncode` (0 on success)
      - `stdout` (the full console output)
      - `stderr` (any error output)
      - `cmd` (the command used)

-----

##  Implementation Details

### How it Works

The `by llm()` functions in `main.jac` are delegated to the LLM model you bind in your Jac code:

```jac
import from byllm { Model }
glob llm = Model(model_name="gemini/gemini-2.0-flash");
```

The FastAPI adapter in `app.py` runs the Jac program via a subprocess, using a robust command to ensure compatibility:

```python
# The adapter tries this for reliability, with a fallback
[sys.executable, "-m", "jaclang.cli.cli", "run", "main.jac"]
```

### Improving LLM Accuracy

If the AI's hint doesn't match the "judge's" hint, you can try:

  * **Lowering the temperature** for less randomness:
    ```jac
    glob llm = Model(model_name="gemini/gemini-2.0-flash", temperature=0.2);
    ```
  * **Adding a deterministic fallback** in your Jac code:
    ```jac
    def coached_hint(secret: int, guess: int) -> Hint {
        let ai   = coach(secret, guess);
        let gold = judge(secret, guess);
        return ai if ai == gold else gold;  # prefer the judge's hint on a disagreement
    }
    ```

-----

## ⚠️ Troubleshooting

1.  **`name 'llm' is not defined`**: You must declare the `glob llm` model before using `by llm()` functions.
2.  **`madoka... Python.h: No such file or directory`**: On Linux/WSL, you may need to install Python development headers and build tools:
    `sudo apt update && sudo apt -y install python3.12-dev build-essential pkg-config`
3.  **`jac: command not found`**: Activate your virtual environment: `source .venv/bin/activate`.
4.  **`No module named jaclang.__main__`**: The adapter already handles this by calling `python -m jaclang.cli.cli`.
5.  **No AI output / authentication errors on cloud**: Ensure your `GEMINI_API_KEY` is correctly set in **Railway's Variables**.
6.  **Mermaid/images don't show locally**: These render on GitHub. For local previews, use a VS Code extension or the native preview feature.

-----
## License

This project is open-source under the MIT License.
