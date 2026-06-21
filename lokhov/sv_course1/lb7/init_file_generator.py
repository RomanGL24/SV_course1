#!/usr/bin/env python3

import random

# Параметры генерации
data_count = 256  # Число данных
bit_width = 48    # Разрядность данных (в битах)

# Генерация случайных данных
data = []
for _ in range(data_count):
    # Генерируем случайное число в диапазоне для заданной разрядности
    max_value = (1 << bit_width) - 1  # Максимальное значение для bit_width бит
    value = random.randint(0, max_value)
    data.append(value)

# Запись данных в файл
with open('memfile.dat', 'w') as f:
    for value in data:
        # Преобразуем в шестнадцатеричный формат без префикса 0x
        hex_value = format(value, f'0{bit_width//4}x')
        f.write(f"{hex_value}\n")

print(f"Сгенерировано {data_count} значений разрядностью {bit_width} бит")
print("Данные сохранены в файл memfile.dat")