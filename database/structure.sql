-- database/structure.sql

-- Создание базы данных (если не существует)
CREATE DATABASE IF NOT EXISTS blog_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE blog_db;

-- 1. Таблица авторов (users)
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    bio TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Таблица категорий
DROP TABLE IF EXISTS categories;
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Таблица тегов
DROP TABLE IF EXISTS tags;
CREATE TABLE tags (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE,
    slug VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Главная таблица статей
DROP TABLE IF EXISTS articles;
CREATE TABLE articles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE,
    content TEXT NOT NULL,
    excerpt TEXT,
    author_id INT NOT NULL,
    category_id INT NOT NULL,
    reading_time INT DEFAULT 5,
    views INT DEFAULT 0,
    status ENUM('draft', 'published') DEFAULT 'published',
    published_at DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Внешние ключи
    FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    
    -- Индексы для оптимизации запросов
    INDEX idx_author (author_id),
    INDEX idx_category (category_id),
    INDEX idx_status (status),
    INDEX idx_published (published_at),
    INDEX idx_views (views),
    
    -- Полнотекстовый индекс для поиска
    FULLTEXT KEY ft_search (title, content, excerpt)
);

-- 5. Связующая таблица статьи-теги (многие ко многим)
DROP TABLE IF EXISTS article_tags;
CREATE TABLE article_tags (
    article_id INT NOT NULL,
    tag_id INT NOT NULL,
    
    PRIMARY KEY (article_id, tag_id),
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- 6. Таблица комментариев 
DROP TABLE IF EXISTS comments;
CREATE TABLE comments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    article_id INT NOT NULL,
    author_name VARCHAR(100) NOT NULL,
    author_email VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    
    INDEX idx_article (article_id),
    INDEX idx_status (status),
    INDEX idx_created (created_at)
);

-- 7. Таблица администраторов (НОВАЯ)
DROP TABLE IF EXISTS admin_users;
CREATE TABLE admin_users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(150) NOT NULL,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Вставка тестовых данных

-- Авторы
INSERT INTO users (id, name, email, bio) VALUES
(1, 'Светлана', 'svetlana@blog.ru', 'Преподаватель английского языка'),
(2, 'Дмитрий', 'dmitry@blog.ru', 'Преподаватель английского и японского языков'),
(3, 'Мария', 'maria@blog.ru', 'Преподаватель английского языка');

-- Категории
INSERT INTO categories (id, name, slug, description) VALUES
(1, 'Грамматика', 'grammar', 'Статьи о грамматике'),
(2, 'Тесты', 'test', 'Определите ваш уровень'),
(3, 'Ссылки на другие сайты', 'links', 'Полезные ресурсы'),
(4, 'Советы по изучению', 'advises', 'Всё, что может облегчить изучение');

-- Теги
INSERT INTO tags (name, slug) VALUES
('Грамматика', 'grammar'),
('Фильмы', 'films'),
('Сериалы', 'series'),
('Чтение', 'reading'),
('Говорение', 'speaking'),
('Учебники', 'books'),
('Советы', 'advices'),
('Тесты', 'tests');

-- Статьи
INSERT INTO articles (id, title, slug, content, excerpt, author_id, category_id, reading_time, published_at, views) VALUES
(1, 'Все времена глагола в английском языке', 'vse-vremena-glagola-v-anglijskom-yazyke', 
'Present Simple или Present Continuous? Past Simple или Present Perfect? Подобные вопросы то и дело крутятся в головах тех, кто изучает английский. Давайте разбираться, как сделать правильный выбор между временами глагола. ',
'Как не запутаться во временах',
1, 1, 8, '2025-07-24', 125),

(2, '8 сайтов с английскими текстами: идеальная подборка для изучения', '8-sajtov-s-anglijskimi-tekstami',
'Обучение английскому языку через чтение — ключевой этап. Познакомьтесь с подборкой из 8 сайтов, где вы сможете найти разнообразные статьи на английском к уроку. ',
'Лучшие сайты для изучения английского языка через чтение',
1, 3, 12, '2025-07-23', 89),

(3, 'Определите уровень английского языка', 'opredelite-uroven-anglijskogo-yazyka',
'Всего 36 вопросов, по девять в каждом разделе, позволят провести комплексную оценку уровня владения английским языком.',
'Определите ваш уровень владения английским языком',
2, 1, 10, '2025-07-22', 156),

(4, 'Секреты полиглотов', 'sekrety-polyglotov',
'Лучшие секреты полиглотов по изучению иностранных языков. 7 мифов, которые нужно забыть и 14 отличных идей по изучению английского',
'Разбираем популярные мифы и советы по изучению',
2, 4, 9, '2025-07-21', 94),

(5, 'Где смотреть сериалы и фильмы на английском', 'serialy-na-anglijskom-s-subtitrami-i-perevodom',
'Один из лучших способов прокачать английский — смотреть фильмы и сериалы в оригинале с субтитрами. Так можно и лексику обогатить, и произношение улучшить. В этом материале собрали топ-10 сервисов для online просмотра.',
'Где можно посмотреть фильмы и сериалы на языке оригинала',
2, 3, 7, '2025-07-20', 67);

-- Связи статьи-теги
INSERT INTO article_tags (article_id, tag_id) VALUES
-- Статья 1: Времена глаголов
(1, 1), -- Грамматика
(1, 7), -- Советы

-- Статья 2: Чтение
(2, 4), -- Чтение
(2, 1), -- Грамматика

-- Статья 3: Определите уровень английского языка
(3, 7), -- Советы
(3, 8), -- Тесты

-- Статья 4: Секреты полиглотов
(4, 5), -- Говорение
(4, 7), -- Советы

-- Статья 5: Фильмы и сериалы
(5, 2), -- Фильмы
(5, 3); -- Сериалы

-- Тестовые комментарии
INSERT INTO comments (article_id, author_name, author_email, content, status) VALUES
(1, 'Усердный ученик', 'learn@example.com', 'Отличная статья!', 'approved'),
(1, 'Happy English', 'happy@example.com', 'А что вы думаете про метод AJATT?', 'approved'),
(2, 'Максим', 'maxim@example.com', 'Я ничего не понял', 'pending'),
(3, 'Кристина', 'kris@example.com', 'Теперь я наконец выучу английский', 'approved'),
(4, 'Сергей', 'sergey@example.com', 'Я просто мимо проходил', 'approved');

-- Тестовый администратор (пароль: admin123)
INSERT INTO admin_users (username, password_hash, email) VALUES
('admin', '$2y$12$/qxv/vS3TseY9sYDvlhkz.DlmdKbEhjAwPGfVDdJ61Y10iz8DdrvO', 'admin@blog.ru'),
('moderator', '$2y$12$/qxv/vS3TseY9sYDvlhkz.DlmdKbEhjAwPGfVDdJ61Y10iz8DdrvO', 'moderator@blog.ru');