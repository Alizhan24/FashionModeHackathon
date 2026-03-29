import os
import json
from dotenv import load_dotenv
from supabase import create_client, Client

load_dotenv(dotenv_path='c:/Projects/other/FashionModeHackathon/backend/.env')

url: str = os.environ.get("SUPABASE_URL")
key: str = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
supabase: Client = create_client(url, key)

products = [
  {
    "id": "11111111-1234-4a1b-8c2d-e5f6a7b8c9d0",
    "name": "Худи BRNX",
    "description": "Стиль и минимализм. Добавив аксессуары, ваш образ будет меняться под настроение.",
    "category": "top",
    "style": "casual",
    "color": "grey_melange",
    "material": "cotton_blend",
    "sizes": ["Oversize"],
    "price": 34800,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/brnx_hoodie.jpg",
    "embedding": None
  },
  {
    "id": "22222222-2345-4b2c-9d3e-f1a2b3c4d5e6",
    "name": "Платье-футболка ALL.INN",
    "description": "Свободное платье-футболка. Максимальный комфорт для повседневной носки.",
    "category": "dress",
    "style": "casual",
    "color": "taupe",
    "material": "cotton",
    "sizes": ["S", "M", "L"],
    "price": 32000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_dress.jpg",
    "embedding": None
  },
  {
    "id": "33333333-3456-4c3d-0e4f-g2h3i4j5k6l7",
    "name": "Юбка ALL.INN",
    "description": "Базовая длинная юбка прямого кроя (макси).",
    "category": "bottom",
    "style": "casual",
    "color": "black",
    "material": "cotton_blend",
    "sizes": ["S", "M", "L", "XL"],
    "price": 23500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_skirt.jpg",
    "embedding": None
  },
  {
    "id": "44444444-4567-4d4e-1f5g-h6i7j8k9l0m1",
    "name": "Футболка ALL.INN",
    "description": "Оверсайз футболка со спущенным плечевым швом.",
    "category": "top",
    "style": "casual",
    "color": "white",
    "material": "cotton",
    "sizes": ["S", "M", "L"],
    "price": 24500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_tshirt_w.jpg",
    "embedding": None
  },
  {
    "id": "55555555-5678-4e5f-2g6h-i1j2k3l4m5n6",
    "name": "Лонгслив SKIN",
    "description": "Обтягивающий лонгслив, создающий эффект 'второй кожи'.",
    "category": "top",
    "style": "casual",
    "color": "taupe",
    "material": "viscose",
    "sizes": ["XS", "S", "M"],
    "price": 22000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/skin_longsleeve.jpg",
    "embedding": None
  },
  {
    "id": "66666666-6789-4f6g-3h7i-j2k3l4m5n6o7",
    "name": "Велюровый костюм ZEN",
    "description": "Комплект из худи на молнии и брюк. Премиальный велюр для абсолютного комфорта.",
    "category": "suit",
    "style": "lounge",
    "color": "black",
    "material": "velour",
    "sizes": ["S", "M", "L"],
    "price": 42000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/zen_suit_black.jpg",
    "embedding": None
  },
  {
    "id": "77777777-7890-4g7h-4i8j-k3l4m5n6o7p8",
    "name": "Джоггеры BRNX",
    "description": "Спортивные брюки свободного кроя. Идеально дополняют худи BRNX.",
    "category": "bottom",
    "style": "sport",
    "color": "grey_melange",
    "material": "cotton_blend",
    "sizes": ["S", "M", "L", "XL"],
    "price": 26500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/brnx_joggers.jpg",
    "embedding": None
  },
  {
    "id": "88888888-8901-4h8i-5j9k-l4m5n6o7p8q9",
    "name": "Брюки палаццо ALL.INN",
    "description": "Широкие брюки с высокой посадкой. Базовый элемент для создания строгих и расслабленных образов.",
    "category": "bottom",
    "style": "smart_casual",
    "color": "black",
    "material": "suit_fabric",
    "sizes": ["S", "M", "L"],
    "price": 28500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_palazzo.jpg",
    "embedding": None
  },
  {
    "id": "99999999-9012-4i9j-6k0l-m5n6o7p8q9r0",
    "name": "Свитшот ALL.INN",
    "description": "Базовый свитшот без капюшона. Плотный хлопок, который отлично держит форму.",
    "category": "top",
    "style": "casual",
    "color": "graphite",
    "material": "cotton_blend",
    "sizes": ["S", "M", "L"],
    "price": 29000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_sweatshirt.jpg",
    "embedding": None
  },
  {
    "id": "aaaaaaaa-0123-4j0k-7l1m-n6o7p8q9r0s1",
    "name": "Кардиган OVER",
    "description": "Объемный вязаный кардиган на пуговицах из раздела 'Кардиганы и кофты'.",
    "category": "top",
    "style": "casual",
    "color": "milk",
    "material": "wool_blend",
    "sizes": ["Oversize"],
    "price": 36000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/over_cardigan.jpg",
    "embedding": None
  },
  {
    "id": "bbbbbbbb-1234-4k1l-8m2n-o7p8q9r0s1t2",
    "name": "Топ SKIN",
    "description": "Укороченный облегающий топ. Отлично смотрится в паре с брюками с высокой талией.",
    "category": "top",
    "style": "casual",
    "color": "black",
    "material": "viscose",
    "sizes": ["XS", "S", "M"],
    "price": 14000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/skin_top.jpg",
    "embedding": None
  },
  {
    "id": "cccccccc-2345-4l2m-9n3o-p8q9r0s1t2u3",
    "name": "Платье миди ZEN",
    "description": "Лаконичное платье длины миди. Элегантность и комфорт в каждом движении.",
    "category": "dress",
    "style": "evening",
    "color": "emerald",
    "material": "silk_blend",
    "sizes": ["S", "M", "L"],
    "price": 35000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/zen_midi_dress.jpg",
    "embedding": None
  },
  {
    "id": "dddddddd-3456-4m3n-0o4p-q9r0s1t2u3v4",
    "name": "Лонгслив ALL.INN",
    "description": "Свободный лонгслив со спущенным плечом. База для многослойных аутфитов.",
    "category": "top",
    "style": "casual",
    "color": "black",
    "material": "cotton",
    "sizes": ["S", "M", "L", "XL"],
    "price": 25000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_longsleeve_blk.jpg",
    "embedding": None
  },
  {
    "id": "eeeeeeee-4567-4n4o-1p5q-r0s1t2u3v4w5",
    "name": "Шорты трикотажные BRNX",
    "description": "Свободные шорты до колена. Идеальный выбор для летних прогулок.",
    "category": "bottom",
    "style": "sport",
    "color": "grey_melange",
    "material": "cotton_blend",
    "sizes": ["S", "M", "L"],
    "price": 18500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/brnx_shorts.jpg",
    "embedding": None
  },
  {
    "id": "ffffffff-5678-4o5p-2q6r-s1t2u3v4w5x6",
    "name": "Водолазка SKIN",
    "description": "Базовая водолазка с высоким горлом из мягкой, облегающей ткани.",
    "category": "top",
    "style": "casual",
    "color": "taupe",
    "material": "viscose",
    "sizes": ["XS", "S", "M"],
    "price": 23500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/skin_turtleneck.jpg",
    "embedding": None
  },
  {
    "id": "1a2b3c4d-6789-4p6q-3r7s-t2u3v4w5x6y7",
    "name": "Юбка макси ZEN",
    "description": "Струящаяся юбка макси. Добавляет легкости любому образу.",
    "category": "bottom",
    "style": "casual",
    "color": "graphite",
    "material": "viscose_blend",
    "sizes": ["S", "M", "L"],
    "price": 27000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/zen_maxi_skirt.jpg",
    "embedding": None
  },
  {
    "id": "2b3c4d5e-7890-4q7r-4s8t-u3v4w5x6y7z8",
    "name": "Базовая майка ALL.INN",
    "description": "Классическая майка в рубчик. Незаменимая вещь в гардеробе.",
    "category": "top",
    "style": "casual",
    "color": "white",
    "material": "cotton",
    "sizes": ["XS", "S", "M", "L"],
    "price": 12500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_tank_top.jpg",
    "embedding": None
  },
  {
    "id": "3c4d5e6f-8901-4r8s-5t9u-v4w5x6y7z8a9",
    "name": "Футболка ALL.INN (Черная)",
    "description": "Оверсайз футболка со спущенным плечевым швом в строгом черном цвете.",
    "category": "top",
    "style": "casual",
    "color": "black",
    "material": "cotton",
    "sizes": ["S", "M", "L"],
    "price": 24500,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/all_inn_tshirt_blk.jpg",
    "embedding": None
  },
  {
    "id": "4d5e6f7g-9012-4s9t-6u0v-w5x6y7z8a9b0",
    "name": "Пальто AVISHU Noir",
    "description": "Двубортное пальто прямого кроя из раздела 'Верхняя одежда'.",
    "category": "outerwear",
    "style": "formal",
    "color": "black",
    "material": "wool",
    "sizes": ["S", "M", "L"],
    "price": 75000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/avishu_coat_noir.jpg",
    "embedding": None
  },
  {
    "id": "5e6f7g8h-0123-4t0u-7v1w-x6y7z8a9b0c1",
    "name": "Укороченное худи ZEN",
    "description": "Худи свободного кроя, укороченная модель. Отлично сочетается с джоггерами высокой посадки.",
    "category": "top",
    "style": "casual",
    "color": "taupe",
    "material": "cotton_blend",
    "sizes": ["S", "M"],
    "price": 31000,
    "image_url": "https://avishu.kz/wp-content/uploads/2023/10/zen_cropped_hoodie.jpg",
    "embedding": None
  }
]

import uuid

for p in products:
    p['id'] = str(uuid.uuid4())

# Insert products
print("Seeding products...")
response = supabase.table('products').insert(products).execute()
print(f"Inserted {len(response.data)} products successfully.")

# Create test users
print("Seeding test users...")
test_users = [
    {"email": "client@avishu.kz", "password": "password123", "role": "client"},
    {"email": "franchisee@avishu.kz", "password": "password123", "role": "franchisee"},
    {"email": "production@avishu.kz", "password": "password123", "role": "production"},
]

for tu in test_users:
    try:
        # Create user via Auth Admin API
        user_response = supabase.auth.admin.create_user({
            "email": tu["email"],
            "password": tu["password"],
            "email_confirm": True,
            "user_metadata": {"role": tu["role"]}
        })
        user_id = user_response.user.id
        
        # Explicitly set the role in public.users just in case the trigger didn't catch metadata
        try:
            supabase.table("users").update({"role": tu["role"]}).eq("id", user_id).execute()
        except Exception as e:
            # If the row doesn't exist yet, insert it
            supabase.table("users").insert({"id": user_id, "role": tu["role"]}).execute()
            
        print(f"Created user: {tu['email']} (role: {tu['role']})")
    except Exception as e:
        print(f"Skipped {tu['email']} (already exists or error: {str(e)[:50]}...)")

print("\nDatabase seeded successfully!")
