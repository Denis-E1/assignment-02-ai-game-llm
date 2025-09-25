# A2 — AI-Enhanced Gameplay using `by llm()`

# 1) Bind the global LLM model used by `by llm()`
import from byllm { Model }
glob llm = Model(model_name="gemini/gemini-2.0-flash");

# 2) Game types & logic
enum Hint { HIGHER, LOWER, CORRECT }

def judge(secret: int, guess: int) -> Hint {
    if guess < secret { return Hint.HIGHER; }
    if guess > secret { return Hint.LOWER; }
    return Hint.CORRECT;
}

# 3) AI functions delegated to the LLM (meaning-typed)
def coach(secret: int, guess: int) -> Hint by llm();
def explain(secret: int, guess: int, hint: Hint) -> str by llm();

with entry {
    let secret = 57;
    let guess  = 72;

    let gold = judge(secret, guess);
    let ai   = coach(secret, guess);

    print("Secret:", secret, "Guess:", guess);
    print("Judge (truth):", gold);
    print("AI coach (by llm):", ai);

    let why = explain(secret, guess, ai);
    print("Why:", why);
}
