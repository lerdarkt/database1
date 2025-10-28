DROP TABLE IF EXISTS TrackCollection;
DROP TABLE IF EXISTS Track;
DROP TABLE IF EXISTS Collection;
DROP TABLE IF EXISTS AlbumArtist;
DROP TABLE IF EXISTS ArtistGenre;
DROP TABLE IF EXISTS Album;
DROP TABLE IF EXISTS Genre;
DROP TABLE IF EXISTS Artist;


CREATE TABLE Genre (
    GenreID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    CreatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Artist (
    ArtistID SERIAL PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Bio TEXT,
    CreatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Album (
    AlbumID SERIAL PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    ReleaseYear INT NOT NULL CHECK (ReleaseYear >= 1900 AND ReleaseYear <= EXTRACT(YEAR FROM CURRENT_DATE) + 1),
    CoverURL VARCHAR(500),
    CreatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Track (
    TrackID SERIAL PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    Duration INT NOT NULL CHECK (Duration > 0 AND Duration <= 3600), -- от 1 сек до 1 часа
    TrackNumber INT CHECK (TrackNumber > 0),
    AudioFileURL VARCHAR(500),
    AlbumID INT NOT NULL,
    CreatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
 
    CONSTRAINT fk_track_album
        FOREIGN KEY (AlbumID) 
        REFERENCES Album(AlbumID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    
    CONSTRAINT unique_track_in_album 
        UNIQUE (AlbumID, TrackNumber)
);


CREATE TABLE Collection (
    CollectionID SERIAL PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    ReleaseYear INT NOT NULL CHECK (ReleaseYear >= 1900 AND ReleaseYear <= EXTRACT(YEAR FROM CURRENT_DATE) + 1),
    Description TEXT,
    CoverURL VARCHAR(500),
    CreatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE ArtistGenre (
    ArtistID INT NOT NULL,
    GenreID INT NOT NULL,
    AssignedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Составной первичный ключ
    PRIMARY KEY (ArtistID, GenreID),
    
    -- Связи с Исполнителями
    CONSTRAINT fk_artistgenre_artist
        FOREIGN KEY (ArtistID)
        REFERENCES Artist(ArtistID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Связи с Жанрами
    CONSTRAINT fk_artistgenre_genre
        FOREIGN KEY (GenreID)
        REFERENCES Genre(GenreID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Промежуточная таблица: Альбомы-Исполнители (многие-ко-многим)
CREATE TABLE AlbumArtist (
    AlbumID INT NOT NULL,
    ArtistID INT NOT NULL,
    IsMainArtist BOOLEAN DEFAULT TRUE,
    JoinedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Составной первичный ключ
    PRIMARY KEY (AlbumID, ArtistID),
    
    -- Связи с Альбомами
    CONSTRAINT fk_albumartist_album
        FOREIGN KEY (AlbumID)
        REFERENCES Album(AlbumID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Связи с Исполнителями
    CONSTRAINT fk_albumartist_artist
        FOREIGN KEY (ArtistID)
        REFERENCES Artist(ArtistID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Промежуточная таблица: Треки-Сборники (многие-ко-многим)
CREATE TABLE TrackCollection (
    TrackID INT NOT NULL,
    CollectionID INT NOT NULL,
    AddedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    OrderInCollection INT CHECK (OrderInCollection > 0),
    
    -- Составной первичный ключ
    PRIMARY KEY (TrackID, CollectionID),
    
    -- Связи с Треками
    CONSTRAINT fk_trackcollection_track
        FOREIGN KEY (TrackID)
        REFERENCES Track(TrackID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Связи с Сборниками
    CONSTRAINT fk_trackcollection_collection
        FOREIGN KEY (CollectionID)
        REFERENCES Collection(CollectionID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Уникальность порядка в сборнике
    CONSTRAINT unique_order_in_collection 
        UNIQUE (CollectionID, OrderInCollection)
);



-- Индексы для таблицы Track
CREATE INDEX idx_track_album_id ON Track(AlbumID);
CREATE INDEX idx_track_title ON Track(Title);

-- Индексы для таблицы ArtistGenre
CREATE INDEX idx_artistgenre_artist_id ON ArtistGenre(ArtistID);
CREATE INDEX idx_artistgenre_genre_id ON ArtistGenre(GenreID);

-- Индексы для таблицы AlbumArtist
CREATE INDEX idx_albumartist_album_id ON AlbumArtist(AlbumID);
CREATE INDEX idx_albumartist_artist_id ON AlbumArtist(ArtistID);

-- Индексы для таблицы TrackCollection
CREATE INDEX idx_trackcollection_track_id ON TrackCollection(TrackID);
CREATE INDEX idx_trackcollection_collection_id ON TrackCollection(CollectionID);
CREATE INDEX idx_trackcollection_order ON TrackCollection(CollectionID, OrderInCollection);

-- Индексы для поиска
CREATE INDEX idx_artist_name ON Artist(Name);
CREATE INDEX idx_album_title ON Album(Title);
CREATE INDEX idx_album_year ON Album(ReleaseYear);
CREATE INDEX idx_collection_title ON Collection(Title);
CREATE INDEX idx_collection_year ON Collection(ReleaseYear);



-- Комментарии к таблицам
COMMENT ON TABLE Artist IS 'Хранит информацию о музыкальных исполнителях';
COMMENT ON TABLE Genre IS 'Справочник музыкальных жанров';
COMMENT ON TABLE Album IS 'Альбомы, выпущенные исполнителями';
COMMENT ON TABLE Track IS 'Музыкальные треки, принадлежащие альбомам';
COMMENT ON TABLE Collection IS 'Музыкальные сборники различных треков';
COMMENT ON TABLE ArtistGenre IS 'Связь многие-ко-многим между исполнителями и жанрами';
COMMENT ON TABLE AlbumArtist IS 'Связь многие-ко-многим между альбомами и исполнителями';
COMMENT ON TABLE TrackCollection IS 'Связь многие-ко-многим между треками и сборниками';

-- Комментарии к полям
COMMENT ON COLUMN Track.Duration IS 'Длительность трека в секундах';
COMMENT ON COLUMN Track.TrackNumber IS 'Порядковый номер трека в альбоме';
COMMENT ON COLUMN AlbumArtist.IsMainArtist IS 'TRUE если исполнитель основной, FALSE если участвовал как гость';
COMMENT ON COLUMN TrackCollection.OrderInCollection IS 'Порядковый номер трека в сборнике';


-- Вставка тестовых жанров
INSERT INTO Genre (Name, Description) VALUES 
    ('Rock', 'Рок-музыка различных направлений'),
    ('Pop', 'Популярная музыка'),
    ('Jazz', 'Джазовая музыка'),
    ('Classical', 'Классическая музыка'),
    ('Electronic', 'Электронная музыка'),
    ('Hip Hop', 'Хип-хоп и рэп')
ON CONFLICT (Name) DO NOTHING;

-- Вставка тестовых исполнителей
INSERT INTO Artist (Name, Bio) VALUES 
    ('The Beatles', 'Британская рок-группа из Ливерпуля'),
    ('Queen', 'Британская рок-группа'),
    ('Miles Davis', 'Американский джазовый трубач'),
    ('Daft Punk', 'Французский электронный дуэт'),
    ('Taylor Swift', 'Американская певица и автор песен')
ON CONFLICT DO NOTHING;

-- Вставка тестовых альбомов
INSERT INTO Album (Title, ReleaseYear, CoverURL) VALUES 
    ('Abbey Road', 1969, 'https://example.com/abbeyroad.jpg'),
    ('A Night at the Opera', 1975, 'https://example.com/nightatopera.jpg'),
    ('Kind of Blue', 1959, 'https://example.com/kindofblue.jpg'),
    ('Random Access Memories', 2013, 'https://example.com/ram.jpg'),
    ('1989', 2014, 'https://example.com/1989.jpg')
ON CONFLICT DO NOTHING;

-- Вставка связей исполнителей с жанрами
INSERT INTO ArtistGenre (ArtistID, GenreID) VALUES 
    (1, 1), -- The Beatles - Rock
    (1, 2), -- The Beatles - Pop
    (2, 1), -- Queen - Rock
    (3, 3), -- Miles Davis - Jazz
    (4, 5), -- Daft Punk - Electronic
    (5, 2)  -- Taylor Swift - Pop
ON CONFLICT DO NOTHING;

-- Вставка связей альбомов с исполнителями
INSERT INTO AlbumArtist (AlbumID, ArtistID, IsMainArtist) VALUES 
    (1, 1, TRUE),  -- Abbey Road - The Beatles
    (2, 2, TRUE),  -- A Night at the Opera - Queen
    (3, 3, TRUE),  -- Kind of Blue - Miles Davis
    (4, 4, TRUE),  -- Random Access Memories - Daft Punk
    (5, 5, TRUE)   -- 1989 - Taylor Swift
ON CONFLICT DO NOTHING;

-- Вставка тестовых треков
INSERT INTO Track (Title, Duration, TrackNumber, AlbumID, AudioFileURL) VALUES 
    ('Come Together', 259, 1, 1, 'https://example.com/come_together.mp3'),
    ('Something', 182, 2, 1, 'https://example.com/something.mp3'),
    ('Bohemian Rhapsody', 354, 1, 2, 'https://example.com/bohemian.mp3'),
    ('So What', 562, 1, 3, 'https://example.com/sowhat.mp3'),
    ('Get Lucky', 369, 1, 4, 'https://example.com/getlucky.mp3'),
    ('Shake It Off', 219, 1, 5, 'https://example.com/shakeitoff.mp3')
ON CONFLICT DO NOTHING;

-- Вставка тестовых сборников
INSERT INTO Collection (Title, ReleaseYear, Description) VALUES 
    ('Best of Rock', 2020, 'Лучшие рок-композиции всех времен'),
    ('Jazz Classics', 2019, 'Классические джазовые произведения'),
    ('Pop Hits 2010s', 2021, 'Популярные хиты 2010-х годов')
ON CONFLICT DO NOTHING;

-- Вставка связей треков со сборниками
INSERT INTO TrackCollection (TrackID, CollectionID, OrderInCollection) VALUES 
    (1, 1, 1),  -- Come Together в Best of Rock
    (3, 1, 2),  -- Bohemian Rhapsody в Best of Rock
    (4, 2, 1),  -- So What в Jazz Classics
    (5, 3, 1),  -- Get Lucky в Pop Hits 2010s
    (6, 3, 2)   -- Shake It Off в Pop Hits 2010s
ON CONFLICT DO NOTHING;



-- Вывод информации о созданных таблицах
SELECT 
    table_name,
    string_agg(column_name, ', ' ORDER BY ordinal_position) as columns
FROM information_schema.columns 
WHERE table_schema = 'public'
GROUP BY table_name
ORDER BY table_name;

-- Проверка количества записей в таблицах
SELECT 'Artist' as table_name, COUNT(*) as record_count FROM Artist
UNION ALL SELECT 'Genre', COUNT(*) FROM Genre
UNION ALL SELECT 'Album', COUNT(*) FROM Album
UNION ALL SELECT 'Track', COUNT(*) FROM Track
UNION ALL SELECT 'Collection', COUNT(*) FROM Collection
UNION ALL SELECT 'ArtistGenre', COUNT(*) FROM ArtistGenre
UNION ALL SELECT 'AlbumArtist', COUNT(*) FROM AlbumArtist
UNION ALL SELECT 'TrackCollection', COUNT(*) FROM TrackCollection;

-- =============================================
-- СООБЩЕНИЕ ОБ УСПЕШНОМ СОЗДАНИИ БАЗЫ ДАННЫХ
-- =============================================

DO $$ 
BEGIN
    RAISE NOTICE '✅ База данных музыкального сервиса успешно создана!';
    RAISE NOTICE '📊 Создано таблиц: 8';
    RAISE NOTICE '🎵 Добавлено тестовых данных: исполнители, альбомы, треки, сборники';
END $$;


