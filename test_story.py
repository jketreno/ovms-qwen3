from openai import OpenAI # type: ignore

client = OpenAI(base_url="http://ovms:8000/v3", api_key="unused")

stream = client.chat.completions.create(
    model="Qwen/Qwen3-8B",
    messages=[
        {
            "role": "system",
            "content": "You tell short horror stories; the kind told at campfires. Provide direct, concise response without showing your thinking process or reasoning steps.",
        },
        {"role": "user", "content": "Tell me a story"},
    ],
    max_tokens=500,
    stream=True,
)

for chunk in stream:
    if chunk.choices[0].delta.content is not None:
        print(chunk.choices[0].delta.content, end="", flush=True)
