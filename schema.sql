-- ============================================
-- PASO 1: ELIMINAR TODAS LAS TABLAS EXISTENTES
-- ============================================

-- Eliminar tablas intermedias primero (por las FK)
DROP TABLE IF EXISTS posts_etiquetas CASCADE;
DROP TABLE IF EXISTS posts_categorias CASCADE;

-- Eliminar tablas principales
DROP TABLE IF EXISTS comentarios CASCADE;
DROP TABLE IF EXISTS posts CASCADE;
DROP TABLE IF EXISTS etiquetas CASCADE;
DROP TABLE IF EXISTS categorias CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

-- ============================================
-- PASO 2: CREAR ESQUEMA LIMPIO
-- ============================================

-- Tabla: usuarios
CREATE TABLE usuarios (
    usuarios_id SERIAL PRIMARY KEY,
    tipo_usuario VARCHAR(20) NOT NULL DEFAULT 'usuario',
    nombre_completo VARCHAR(100) NOT NULL,
    nickname VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    activo BOOLEAN DEFAULT true,
    
    CONSTRAINT chk_tipo_usuario CHECK (tipo_usuario IN ('admin', 'usuario', 'moderador')),
    CONSTRAINT chk_edad CHECK (fecha_nacimiento <= CURRENT_DATE - INTERVAL '13 years')
);

-- Tabla: categorias
CREATE TABLE categorias (
    categorias_id SERIAL PRIMARY KEY,
    tipo VARCHAR(50) NOT NULL UNIQUE,
    activo BOOLEAN DEFAULT true
);

-- Tabla: posts
CREATE TABLE posts (
    posts_id SERIAL PRIMARY KEY,
    usuarios_id INTEGER NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    contenido TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'borrador',
    fecha_publicacion TIMESTAMP,
    
    CONSTRAINT fk_posts_usuario FOREIGN KEY (usuarios_id) 
        REFERENCES usuarios(usuarios_id) ON DELETE CASCADE,
    CONSTRAINT chk_status CHECK (status IN ('borrador', 'publicado', 'archivado'))
);

-- Tabla: comentarios
CREATE TABLE comentarios (
    comentarios_id SERIAL PRIMARY KEY,
    posts_id INTEGER NOT NULL,
    usuarios_id INTEGER NOT NULL,
    contenido TEXT NOT NULL,
    fecha_publicacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT true,
    
    CONSTRAINT fk_comentarios_post FOREIGN KEY (posts_id) 
        REFERENCES posts(posts_id) ON DELETE CASCADE,
    CONSTRAINT fk_comentarios_usuario FOREIGN KEY (usuarios_id) 
        REFERENCES usuarios(usuarios_id) ON DELETE CASCADE
);

-- Tabla: etiquetas
CREATE TABLE etiquetas (
    etiquetas_id SERIAL PRIMARY KEY,
    nombre_etiqueta VARCHAR(50) NOT NULL UNIQUE
);

-- Tabla intermedia: posts_categorias
CREATE TABLE posts_categorias (
    posts_id INTEGER NOT NULL,
    categorias_id INTEGER NOT NULL,
    
    PRIMARY KEY (posts_id, categorias_id),
    
    CONSTRAINT fk_pc_post FOREIGN KEY (posts_id) 
        REFERENCES posts(posts_id) ON DELETE CASCADE,
    CONSTRAINT fk_pc_categoria FOREIGN KEY (categorias_id) 
        REFERENCES categorias(categorias_id) ON DELETE CASCADE
);

-- Tabla intermedia: posts_etiquetas
CREATE TABLE posts_etiquetas (
    posts_id INTEGER NOT NULL,
    etiquetas_id INTEGER NOT NULL,
    
    PRIMARY KEY (posts_id, etiquetas_id),
    
    CONSTRAINT fk_pe_post FOREIGN KEY (posts_id) 
        REFERENCES posts(posts_id) ON DELETE CASCADE,
    CONSTRAINT fk_pe_etiqueta FOREIGN KEY (etiquetas_id) 
        REFERENCES etiquetas(etiquetas_id) ON DELETE CASCADE
);

-- ============================================
-- ÍNDICES PARA MEJORAR RENDIMIENTO
-- ============================================

CREATE INDEX idx_posts_usuario ON posts(usuarios_id);
CREATE INDEX idx_posts_status ON posts(status);
CREATE INDEX idx_posts_fecha ON posts(fecha_publicacion DESC);
CREATE INDEX idx_comentarios_post ON comentarios(posts_id);
CREATE INDEX idx_comentarios_usuario ON comentarios(usuarios_id);
CREATE INDEX idx_usuarios_email ON usuarios(email);
CREATE INDEX idx_usuarios_nickname ON usuarios(nickname);

-- Índices para búsquedas de texto
CREATE INDEX idx_posts_titulo ON posts USING gin(to_tsvector('spanish', titulo));
CREATE INDEX idx_posts_contenido ON posts USING gin(to_tsvector('spanish', contenido));

-- ============================================
-- DATOS DE EJEMPLO
-- ============================================

INSERT INTO categorias (tipo) VALUES
    ('Tecnología'),
    ('Deportes'),
    ('Entretenimiento'),
    ('Ciencia'),
    ('Estilo de vida');

INSERT INTO etiquetas (nombre_etiqueta) VALUES
    ('Tutorial'),
    ('Noticia'),
    ('Opinión'),
    ('Guía'),
    ('Reseña'); 
