from google import genai
from google.genai import types
from PIL import Image
import io
import os

def test():
    api_key = 'AIzaSyDo2_5KX6RZ1VG0MgJrjjubUsrUjvaXQA8'
    client = genai.Client(api_key=api_key)
    model = 'gemini-2.0-flash-exp-image-generation'
    prompt = 'test image, small square'
    
    print(f"Testing model: {model}")
    try:
        response = client.models.generate_content(
            model=model,
            contents=prompt,
            config=types.GenerateContentConfig(
                response_modalities=["IMAGE"],
            ),
        )
        print("Response received.")
        for i, part in enumerate(response.candidates[0].content.parts):
            if part.inline_data:
                print(f"Part {i} contains image data.")
                img = Image.open(io.BytesIO(part.inline_data.data))
                img.save("test_gen.png")
                print("Image saved to test_gen.png")
                return
        print("No image data in response.")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    test()
