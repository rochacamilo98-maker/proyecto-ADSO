-- ============================================================
-- CookingMaster - esquema relacional corregido
-- Motor previsto: MySQL 8.0+ / InnoDB
-- Nota: ejecutar en una base de datos de desarrollo o tras respaldo.
-- Este script crea las tablas si no existen; no modifica tablas
-- preexistentes. Para migrar una base existente, revisar antes.
-- ============================================================

CREATE TABLE IF NOT EXISTS `Usuario` (
    `id_usuario` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NULL,
    `correo` VARCHAR(254) NOT NULL,
    `contrasena_hash` VARCHAR(255) NOT NULL,
    `fecha_registro` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id_usuario`),
    UNIQUE KEY `uq_usuario_correo` (`correo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Ingrediente` (
    `id_ingrediente` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `grupo_alimenticio` VARCHAR(50) NULL,
    PRIMARY KEY (`id_ingrediente`),
    UNIQUE KEY `uq_ingrediente_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Alergeno` (
    `id_alergeno` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`id_alergeno`),
    UNIQUE KEY `uq_alergeno_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Ingrediente_Alergeno` (
    `id_ingrediente` INT UNSIGNED NOT NULL,
    `id_alergeno` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_ingrediente`, `id_alergeno`),
    CONSTRAINT `fk_ia_ingrediente`
        FOREIGN KEY (`id_ingrediente`) REFERENCES `Ingrediente` (`id_ingrediente`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_ia_alergeno`
        FOREIGN KEY (`id_alergeno`) REFERENCES `Alergeno` (`id_alergeno`)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Utensilio` (
    `id_utensilio` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `categoria` VARCHAR(50) NULL,
    PRIMARY KEY (`id_utensilio`),
    UNIQUE KEY `uq_utensilio_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Despensa` (
    `id_despensa` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_usuario` INT UNSIGNED NOT NULL,
    `nombre` VARCHAR(100) NOT NULL DEFAULT 'Mi despensa',
    PRIMARY KEY (`id_despensa`),
    UNIQUE KEY `uq_despensa_usuario_nombre` (`id_usuario`, `nombre`),
    CONSTRAINT `fk_despensa_usuario`
        FOREIGN KEY (`id_usuario`) REFERENCES `Usuario` (`id_usuario`)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Despensa_Ingrediente` (
    `id_despensa` INT UNSIGNED NOT NULL,
    `id_ingrediente` INT UNSIGNED NOT NULL,
    `cantidad` DECIMAL(10,3) NULL,
    `unidad` VARCHAR(30) NULL,
    `fecha_actualizacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id_despensa`, `id_ingrediente`),
    CONSTRAINT `fk_di_despensa`
        FOREIGN KEY (`id_despensa`) REFERENCES `Despensa` (`id_despensa`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_di_ingrediente`
        FOREIGN KEY (`id_ingrediente`) REFERENCES `Ingrediente` (`id_ingrediente`)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT `chk_di_cantidad` CHECK (`cantidad` IS NULL OR `cantidad` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Despensa_Utensilio` (
    `id_despensa` INT UNSIGNED NOT NULL,
    `id_utensilio` INT UNSIGNED NOT NULL,
    `cantidad` INT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (`id_despensa`, `id_utensilio`),
    CONSTRAINT `fk_du_despensa`
        FOREIGN KEY (`id_despensa`) REFERENCES `Despensa` (`id_despensa`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_du_utensilio`
        FOREIGN KEY (`id_utensilio`) REFERENCES `Utensilio` (`id_utensilio`)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Receta` (
    `id_receta` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre_receta` VARCHAR(150) NOT NULL,
    `descripcion` TEXT NULL,
    `tiempo_preparacion_min` SMALLINT UNSIGNED NULL,
    `calorias_totales` DECIMAL(8,2) NULL,
    `sin_gluten` BOOLEAN NOT NULL DEFAULT FALSE,
    `instrucciones` TEXT NULL,
    `fecha_creacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id_receta`),
    KEY `idx_receta_nombre` (`nombre_receta`),
    CONSTRAINT `chk_receta_calorias` CHECK (`calorias_totales` IS NULL OR `calorias_totales` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Etiqueta_Dieta` (
    `id_etiqueta` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(50) NOT NULL,
    PRIMARY KEY (`id_etiqueta`),
    UNIQUE KEY `uq_etiqueta_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Receta_Etiqueta_Dieta` (
    `id_receta` INT UNSIGNED NOT NULL,
    `id_etiqueta` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_receta`, `id_etiqueta`),
    CONSTRAINT `fk_red_receta`
        FOREIGN KEY (`id_receta`) REFERENCES `Receta` (`id_receta`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_red_etiqueta`
        FOREIGN KEY (`id_etiqueta`) REFERENCES `Etiqueta_Dieta` (`id_etiqueta`)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Receta_Ingrediente` (
    `id_receta` INT UNSIGNED NOT NULL,
    `id_ingrediente` INT UNSIGNED NOT NULL,
    `cantidad_requerida` DECIMAL(10,3) NULL,
    `unidad` VARCHAR(30) NULL,
    `es_opcional` BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (`id_receta`, `id_ingrediente`),
    CONSTRAINT `fk_ri_receta`
        FOREIGN KEY (`id_receta`) REFERENCES `Receta` (`id_receta`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_ri_ingrediente`
        FOREIGN KEY (`id_ingrediente`) REFERENCES `Ingrediente` (`id_ingrediente`)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT `chk_ri_cantidad` CHECK (`cantidad_requerida` IS NULL OR `cantidad_requerida` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Receta_Utensilio` (
    `id_receta` INT UNSIGNED NOT NULL,
    `id_utensilio` INT UNSIGNED NOT NULL,
    `es_opcional` BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (`id_receta`, `id_utensilio`),
    CONSTRAINT `fk_ru_receta`
        FOREIGN KEY (`id_receta`) REFERENCES `Receta` (`id_receta`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_ru_utensilio`
        FOREIGN KEY (`id_utensilio`) REFERENCES `Utensilio` (`id_utensilio`)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `Usuario_Alergeno` (
    `id_usuario` INT UNSIGNED NOT NULL,
    `id_alergeno` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_usuario`, `id_alergeno`),
    CONSTRAINT `fk_ua_usuario`
        FOREIGN KEY (`id_usuario`) REFERENCES `Usuario` (`id_usuario`)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT `fk_ua_alergeno`
        FOREIGN KEY (`id_alergeno`) REFERENCES `Alergeno` (`id_alergeno`)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fin del esquema.
-- La aplicación debe validar alergias y restricciones antes de recomendar recetas.
-- Para seguridad, almacenar contrasenas como hashes generados por Argon2id,
-- bcrypt o un mecanismo equivalente; nunca guardar contrasenas en texto plano.
