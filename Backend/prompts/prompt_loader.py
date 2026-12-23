import json
from pathlib import Path


PROMPTS_DIR = Path(__file__).resolve().parent
SCHEMAS_DIR = PROMPTS_DIR.parent / "schemas"

PROMPT_VERSION = "2.1"

TASKS = {
    "situation": {
        "prompt": "situation_analysis.txt",
        "schema": "situation.json"
    },
    "message": {
        "prompt": "message_interpretation.txt",
        "schema": "message.json"
    },
    "emotion": {
        "prompt": "emotion_exploration.txt",
        "schema": "emotion.json"
    },
    "response": {
        "prompt": "response_generation.txt",
        "schema": "response.json"
    }
}


def build_prompts(
    shared_prompt,
    task_prompt,
    schema,
    user_input
):

    system_prompt = f"""
{shared_prompt}

==================================================
TASK-SPECIFIC INSTRUCTIONS
==================================================

{task_prompt}

==================================================
OUTPUT REQUIREMENTS
==================================================

أعد كائن JSON واحدًا صالحًا وفقًا للهيكل التالي:

{json.dumps(schema, ensure_ascii=False, indent=2)}

التزم بأسماء الحقول وأنواع البيانات المحددة.

لا تضف Markdown أو نصوصًا خارج JSON.

استخدم مصفوفة فارغة عندما لا توجد عناصر مدعومة.

استخدم نصًا فارغًا للحقول النصية غير المنطبقة.

لا تخترع معلومات لإكمال الحقول المطلوبة.

استخدم status = ok عند تنفيذ المهمة بصورة طبيعية.

استخدم status = insufficient_information عندما
لا تتوفر معلومات كافية لتنفيذ المهمة بصورة مفيدة،
ووضح ذلك باختصار في user_notice.

استخدم status = safety_support عندما تكون
الأولوية للسلامة، وضع رسالة الدعم المناسبة في
user_notice، ولا تواصل تقديم التحليل المعتاد.

عندما لا ينطبق الرد المقترح، استخدم response_type
بقيمة none ونصًا فارغًا في suggested_response،
إذا كانت هذه الحقول موجودة في الهيكل.

لا تعرض خطوات التفكير الداخلي.
"""

    user_prompt = (
        "هذه المعلومات التي قدمها المستخدم:\n\n"
        + json.dumps(
            user_input,
            ensure_ascii=False,
            indent=2
        )
    )

    return system_prompt, user_prompt


def load_prompt(task: str, user_input: dict):

    if task not in TASKS:
        raise ValueError(f"Unsupported AI task: {task}")

    config = TASKS[task]

    shared_prompt = (
        PROMPTS_DIR / "system_prompt.txt"
    ).read_text(encoding="utf-8")

    task_prompt = (
        PROMPTS_DIR / config["prompt"]
    ).read_text(encoding="utf-8")

    schema = json.loads(
        (SCHEMAS_DIR / config["schema"])
        .read_text(encoding="utf-8")
    )

    return build_prompts(
        shared_prompt,
        task_prompt,
        schema,
        user_input
    )
