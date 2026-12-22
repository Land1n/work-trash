% example_read_bin.m — пример использования read_bin()
%
% 1. Создаём тестовый .bin файл (int16, little-endian)
filename = 'test_signal.bin';
x = int16([0 100 -200 32767 -32768 1234]);

fid = fopen(filename, 'wb');
fwrite(fid, x, 'int16');
fclose(fid);

% 2. Читаем его обратно функцией read_bin
y = read_bin(filename, 'int16');
disp('Прочитанные данные (int16):');
disp(y.');

% 3. Побайтовое чтение (uint8)
bytes = read_bin(filename);
disp('Первые 8 байт файла:');
disp(bytes(1:min(8,end)).');

% 4. Проверка
assert(isequal(y(:), x(:)), 'Ошибка: прочитанные данные не совпадают с исходными!');
disp('OK: данные совпадают с исходными.');

delete(filename);
