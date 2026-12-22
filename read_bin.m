function data = read_bin(filename, precision, vectorSize)
% READ_BIN  Читает двоичный (.bin) файл и возвращает его содержимое.
%
%   data = read_bin(filename)
%       Читает файл как uint8 (побайтово). Возвращает вектор-столбец байт.
%
%   data = read_bin(filename, precision)
%       Читает файл с указанным типом данных, например:
%           'uint8', 'int16', 'uint32', 'single', 'double' и т.д.
%
%   data = read_bin(filename, precision, size)
%       Читает данные и формирует массив размером [rows cols] (size = [M N]),
%       либо читает не более N элементов, если size — скаляр.
%       Полезно для матриц/кадров, сохранённых в бинарном виде.
%
%   Примеры:
%       bytes   = read_bin('image.bin');                   % побайтовое чтение
%       samples = read_bin('signal.bin', 'int16');         % 16-битные отсчёты
%       img     = read_bin('frame.bin', 'uint8', [480 640]); % кадр 480x640
%
%   См. также FOPEN, FREAD

if nargin < 2 || isempty(precision)
    precision = 'uint8';        % по умолчанию читаем побайтово
end
if nargin < 3 || isempty(vectorSize)
    vectorSize = Inf;           % читаем всё одним столбцом
end

% --- проверка существования файла -------------------------------------
if ~isfile(filename)
    error('read_bin:fileNotFound', 'Файл не найден: %s', filename);
end

% --- открытие файла ----------------------------------------------------
fid = fopen(filename, 'rb');    % 'rb' — двоичный режим чтения
if fid == -1
    error('read_bin:openFailed', 'Не удалось открыть файл: %s', filename);
end
% гарантируем закрытие дескриптора при любой ошибке
cleanupObj = onCleanup(@() fclose(fid));

% --- порядок байт (little/big endian) ----------------------------------
% По умолчанию little-endian. Для big-endian форматов измените на 'b'.
byteOrder = 'l';

% --- чтение данных ------------------------------------------------------
% '*' — не преобразовывать тип результата; 0 — без пропуска байтов.
data = fread(fid, vectorSize, sprintf('*%s=>%s', precision, precision), 0, byteOrder);

if isempty(data)
    warning('read_bin:emptyData', ...
        'Файл пуст или не удалось прочитать данные типа ''%s'': %s', ...
        precision, filename);
end

% --- приведение к нужной форме (если задана матрица) ------------------
if isvector(vectorSize) && numel(vectorSize) == 2 && all(isfinite(vectorSize))
    expected = vectorSize(1) * vectorSize(2);
    if numel(data) ~= expected
        warning('read_bin:sizeMismatch', ...
            ['Прочитано %d элементов, ожидалось %d для размера [%d %d]. ' ...
             'Данные возвращаются без изменения формы.'], ...
            numel(data), expected, vectorSize(1), vectorSize(2));
    else
        data = reshape(data, vectorSize);
    end
end

end
