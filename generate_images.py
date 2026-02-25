"""
Генератор изображений для MatrasPoint B2B сайта.
Использует Google Gemini API для создания тематических изображений.

Установка зависимостей:
    pip install google-genai Pillow

Использование:
    set GEMINI_API_KEY=ваш_ключ_api
    python generate_images.py

Или передайте ключ аргументом:
    python generate_images.py --api-key ВАШ_КЛЮЧ
"""

import os
import sys
import time
import argparse
from pathlib import Path

try:
    from google import genai
    from google.genai import types
except ImportError:
    print("❌ Установите библиотеку: pip install google-genai")
    sys.exit(1)

try:
    from PIL import Image
    import io
except ImportError:
    print("❌ Установите библиотеку: pip install Pillow")
    sys.exit(1)

# Список изображений для генерации
IMAGES = [
    {
        "filename": "hero_hotel_bedroom.jpg",
        "prompt": "luxurious hotel bedroom, white bed, large windows",
    },
    {
        "filename": "solution_horeca.jpg",
        "prompt": "elegant 5 star hotel suite bedroom, king-size bed, city view",
    },
    {
        "filename": "solution_hostel.jpg",
        "prompt": "modern clean hostel room with sturdy metal bunk beds",
    },
    {
        "filename": "solution_dormitory.jpg",
        "prompt": "worker dormitory room with simple beds and neat interiors",
    },
    {
        "filename": "product_spring_mattress.jpg",
        "prompt": "spring mattress product photography on white background",
    },
    {
        "filename": "product_foam_mattress.jpg",
        "prompt": "polyurethane foam mattress on white background",
    },
    {
        "filename": "product_cotton_mattress.jpg",
        "prompt": "stack of traditional cotton mattresses in a factory",
    },
    {
        "filename": "product_bedding.jpg",
        "prompt": "premium white hotel bedding set on a clean surface",
    },
    {
        "filename": "solution_glamping.jpg",
        "prompt": "luxury safari tent interior, glamping at night, cozy lighting, premium bed",
    },
    {
        "filename": "solution_apartments.jpg",
        "prompt": "modern stylish apartment bedroom, rental property, king-size bed, high quality textiles",
    },
    {
        "filename": "about_manufacturing.jpg",
        "prompt": "clean modern textile manufacturing factory interior",
    },
]


def generate_image(client, prompt: str, output_path: Path, model: str = "gemini-2.0-flash-exp-image-generation"):
    """Генерирует изображение через Gemini API и сохраняет в файл."""
    try:
        response = client.models.generate_content(
            model=model,
            contents=prompt,
            config=types.GenerateContentConfig(
                response_modalities=["IMAGE", "TEXT"],
            ),
        )

        for part in response.candidates[0].content.parts:
            if part.inline_data is not None:
                image = Image.open(io.BytesIO(part.inline_data.data))
                # Конвертируем в RGB если нужно (для JPEG)
                if image.mode in ("RGBA", "P"):
                    image = image.convert("RGB")
                image.save(output_path, "JPEG", quality=90)
                return True

        print(f"  ⚠️  Ответ API не содержит изображения для {output_path.name}")
        return False

    except Exception as e:
        print(f"  ❌ Ошибка при генерации {output_path.name}: {e}")
        return False


def main():
    parser = argparse.ArgumentParser(description="Генератор изображений для MatrasPoint")
    parser.add_argument("--api-key", type=str, help="Gemini API Key")
    parser.add_argument("--model", type=str, default="gemini-2.0-flash-exp-image-generation",
                        help="Модель Gemini (default: gemini-2.0-flash-exp-image-generation)")
    parser.add_argument("--only", type=str, help="Генерировать только указанный файл (например: hero_hotel_bedroom.jpg)")
    parser.add_argument("--skip-existing", action="store_true", help="Пропускать уже существующие файлы")
    args = parser.parse_args()

    # API-ключ: только из аргумента командной строки или переменной окружения
    api_key = args.api_key or os.environ.get("GEMINI_API_KEY")
    if not api_key:
        print("❌ API-ключ не указан!")
        print("   Укажите через: --api-key ВАШ_КЛЮЧ")
        print("   Или через переменную окружения: set GEMINI_API_KEY=ваш_ключ")
        sys.exit(1)

    # Создаем клиент
    client = genai.Client(api_key=api_key)

    # Создаем папку img/
    img_dir = Path(__file__).parent / "img"
    img_dir.mkdir(exist_ok=True)

    # Фильтруем список
    images_to_generate = IMAGES
    if args.only:
        images_to_generate = [img for img in IMAGES if img["filename"] == args.only]
        if not images_to_generate:
            print(f"❌ Файл '{args.only}' не найден в списке. Доступные:")
            for img in IMAGES:
                print(f"   - {img['filename']}")
            sys.exit(1)

    print(f"🎨 MatrasPoint Image Generator")
    print(f"   Модель: {args.model}")
    print(f"   Папка: {img_dir}")
    print(f"   Изображений: {len(images_to_generate)}")
    print()

    success = 0
    skipped = 0
    failed = 0

    for i, img_info in enumerate(images_to_generate, 1):
        output_path = img_dir / img_info["filename"]

        if args.skip_existing and output_path.exists():
            print(f"[{i}/{len(images_to_generate)}] ⏭️  {img_info['filename']} — уже существует, пропуск")
            skipped += 1
            continue

        print(f"[{i}/{len(images_to_generate)}] 🖼️  Генерация {img_info['filename']}...")

        if generate_image(client, img_info["prompt"], output_path, args.model):
            print(f"   ✅ Сохранено: {output_path}")
            success += 1
            print("   ⏳ Пауза 15 сек во избежание лимитов API (429 Resource Exhausted)...")
            time.sleep(15)
        else:
            failed += 1

    print()
    print(f"📊 Результат: ✅ {success} | ⏭️ {skipped} | ❌ {failed}")

    if success + skipped == len(images_to_generate):
        print("🎉 Все изображения готовы! Откройте http://localhost:8150 для проверки.")
    elif failed > 0:
        print("💡 Совет: попробуйте перезапустить скрипт с --skip-existing, чтобы догенерировать только пропущенные.")


if __name__ == "__main__":
    main()
