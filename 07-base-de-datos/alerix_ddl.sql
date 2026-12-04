-- =====================================================================
-- ALERIX – Tienda virtual de productos de seguridad y protección personal
-- Script DDL de la base de datos (MySQL 8.4)
-- Proyecto formativo ADSO · SENA · Ficha 3293963
-- =====================================================================

DROP DATABASE IF EXISTS alerix;
CREATE DATABASE alerix CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE alerix;

-- ---------------------------------------------------------------------
-- Módulo 1. Usuarios y autenticación
-- ---------------------------------------------------------------------

-- Roles de acceso de la plataforma: Cliente, Empleado y Administrador.
CREATE TABLE rol (
  id_rol                   INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del rol (autoincremental).',
  nombre                   VARCHAR(50) NOT NULL COMMENT 'Nombre del rol; valor único.',
  descripcion              VARCHAR(255) NULL COMMENT 'Descripción del alcance del rol.',
  estado                   ENUM('activo', 'inactivo') NOT NULL DEFAULT 'activo' COMMENT 'Estado del rol; se inactiva en lugar de borrarse.',
  CONSTRAINT pk_rol PRIMARY KEY (id_rol),
  CONSTRAINT uq_rol_nombre UNIQUE (nombre)
) ENGINE=InnoDB COMMENT='Roles de acceso de la plataforma: Cliente, Empleado y Administrador.';

-- Permisos sobre las funciones del sistema (por ejemplo, productos.editar).
CREATE TABLE permiso (
  id_permiso               INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del permiso (autoincremental).',
  codigo                   VARCHAR(60) NOT NULL COMMENT 'Código único del permiso, con la forma modulo.accion.',
  modulo                   VARCHAR(60) NOT NULL COMMENT 'Módulo del sistema al que pertenece el permiso.',
  descripcion              VARCHAR(255) NULL COMMENT 'Descripción del permiso.',
  CONSTRAINT pk_permiso PRIMARY KEY (id_permiso),
  CONSTRAINT uq_permiso_codigo UNIQUE (codigo)
) ENGINE=InnoDB COMMENT='Permisos sobre las funciones del sistema (por ejemplo, productos.editar).';

-- Asignación de permisos a los roles (relación muchos a muchos).
CREATE TABLE rol_permiso (
  id_rol                   INT NOT NULL COMMENT 'Rol al que se asigna el permiso; referencia a rol.id_rol.',
  id_permiso               INT NOT NULL COMMENT 'Permiso asignado; referencia a permiso.id_permiso.',
  CONSTRAINT pk_rol_permiso PRIMARY KEY (id_rol, id_permiso),
  CONSTRAINT fk_rol_permiso_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_rol_permiso_permiso FOREIGN KEY (id_permiso) REFERENCES permiso (id_permiso) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Asignación de permisos a los roles (relación muchos a muchos).';

-- Cuentas de los clientes, empleados y administradores.
CREATE TABLE usuario (
  id_usuario               INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del usuario (autoincremental).',
  id_rol                   INT NOT NULL COMMENT 'Rol asignado; referencia a rol.id_rol.',
  nombres                  VARCHAR(80) NOT NULL COMMENT 'Nombres del usuario.',
  apellidos                VARCHAR(80) NOT NULL COMMENT 'Apellidos del usuario.',
  tipo_documento           ENUM('CC', 'TI', 'CE', 'PAS') NOT NULL COMMENT 'Tipo de documento de identidad.',
  numero_documento         VARCHAR(20) NOT NULL COMMENT 'Número de documento; valor único (RN-03).',
  fecha_nacimiento         DATE NOT NULL COMMENT 'Fecha de nacimiento.',
  correo                   VARCHAR(120) NOT NULL COMMENT 'Correo de acceso; valor único (RN-03).',
  telefono                 VARCHAR(15) NOT NULL COMMENT 'Número de celular; valor único (RN-03).',
  contrasena_hash          VARCHAR(255) NOT NULL COMMENT 'Contraseña cifrada con bcrypt; nunca se guarda en texto plano.',
  foto_url                 VARCHAR(255) NULL COMMENT 'Ruta de la fotografía de perfil.',
  direccion_entrega        VARCHAR(200) NULL COMMENT 'Dirección de entrega de los pedidos.',
  barrio                   VARCHAR(80) NULL COMMENT 'Barrio de la dirección de entrega.',
  ciudad                   VARCHAR(60) NULL DEFAULT 'Cali' COMMENT 'Ciudad de la dirección de entrega.',
  intentos_fallidos        TINYINT NOT NULL DEFAULT 0 COMMENT 'Intentos de inicio de sesión fallidos seguidos (0 a 5).',
  bloqueado_hasta          DATETIME NULL COMMENT 'Fin del bloqueo temporal de 15 minutos (RN-04).',
  estado                   ENUM('pendiente', 'activo', 'bloqueado', 'inactivo') NOT NULL DEFAULT 'pendiente' COMMENT 'Estado de la cuenta; inicia en pendiente de activación.',
  fecha_registro           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de registro.',
  fecha_activacion         DATETIME NULL COMMENT 'Fecha y hora de activación de la cuenta.',
  CONSTRAINT pk_usuario PRIMARY KEY (id_usuario),
  CONSTRAINT uq_usuario_numero_documento UNIQUE (numero_documento),
  CONSTRAINT uq_usuario_correo UNIQUE (correo),
  CONSTRAINT uq_usuario_telefono UNIQUE (telefono),
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_usuario_intentos_fallidos CHECK (intentos_fallidos BETWEEN 0 AND 5)
) ENGINE=InnoDB COMMENT='Cuentas de los clientes, empleados y administradores.';

-- Enlaces de un solo uso para activar la cuenta y restablecer la contraseña.
CREATE TABLE token_verificacion (
  id_token                 BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del token (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Usuario dueño del enlace; referencia a usuario.id_usuario.',
  tipo                     ENUM('activacion', 'recuperacion') NOT NULL COMMENT 'Para qué sirve el enlace.',
  token_hash               VARCHAR(255) NOT NULL COMMENT 'Código del enlace, guardado cifrado; valor único.',
  fecha_creacion           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de envío del enlace.',
  fecha_expiracion         DATETIME NOT NULL COMMENT 'Fecha y hora en que el enlace deja de servir.',
  usado                    TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Indica si el enlace ya se usó (0 = no, 1 = sí).',
  CONSTRAINT pk_token_verificacion PRIMARY KEY (id_token),
  CONSTRAINT uq_token_verificacion_token_hash UNIQUE (token_hash),
  CONSTRAINT fk_token_verificacion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT ck_token_verificacion_usado CHECK (usado IN (0, 1)),
  CONSTRAINT ck_token_verificacion_1 CHECK (fecha_expiracion > fecha_creacion)
) ENGINE=InnoDB COMMENT='Enlaces de un solo uso para activar la cuenta y restablecer la contraseña.';

-- Sesiones abiertas por cada usuario en cada dispositivo.
CREATE TABLE sesion (
  id_sesion                BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la sesión (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Usuario dueño de la sesión; referencia a usuario.id_usuario.',
  token                    VARCHAR(255) NOT NULL COMMENT 'Token de sesión (Laravel Sanctum), guardado cifrado; valor único.',
  dispositivo              VARCHAR(120) NULL COMMENT 'Navegador o dispositivo desde el que se abrió la sesión.',
  direccion_ip             VARCHAR(45) NULL COMMENT 'Dirección IP de origen (admite IPv6).',
  recordar                 TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Recordar sesión por 30 días (0 = no, 1 = sí).',
  fecha_inicio             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de inicio de la sesión.',
  fecha_fin                DATETIME NULL COMMENT 'Fecha y hora de cierre de la sesión.',
  activa                   TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Indica si la sesión sigue vigente.',
  CONSTRAINT pk_sesion PRIMARY KEY (id_sesion),
  CONSTRAINT uq_sesion_token UNIQUE (token),
  CONSTRAINT fk_sesion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT ck_sesion_recordar CHECK (recordar IN (0, 1)),
  CONSTRAINT ck_sesion_activa CHECK (activa IN (0, 1))
) ENGINE=InnoDB COMMENT='Sesiones abiertas por cada usuario en cada dispositivo.';

-- Bitácora de auditoría de accesos y operaciones, incluidos los cambios de estado de los pedidos.
CREATE TABLE auditoria (
  id_auditoria             BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del registro (autoincremental).',
  id_usuario               INT NULL COMMENT 'Usuario que hizo la acción; nulo si la hizo el sistema.',
  modulo                   VARCHAR(60) NOT NULL COMMENT 'Módulo donde ocurrió el evento.',
  accion                   VARCHAR(60) NOT NULL COMMENT 'Acción realizada: crear, actualizar, inactivar, acceder, cambiar_estado…',
  entidad                  VARCHAR(60) NOT NULL COMMENT 'Tabla afectada (por ejemplo, pedido).',
  id_entidad               BIGINT NULL COMMENT 'Identificador del registro afectado.',
  valor_anterior           TEXT NULL COMMENT 'Datos antes del cambio (por ejemplo, el estado anterior).',
  valor_nuevo              TEXT NULL COMMENT 'Datos después del cambio (por ejemplo, el estado nuevo).',
  direccion_ip             VARCHAR(45) NULL COMMENT 'Dirección IP desde la que se hizo la acción.',
  fecha_hora               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora del evento.',
  CONSTRAINT pk_auditoria PRIMARY KEY (id_auditoria),
  CONSTRAINT fk_auditoria_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Bitácora de auditoría de accesos y operaciones, incluidos los cambios de estado de los pedidos.';

-- ---------------------------------------------------------------------
-- Módulo 2. Productos e inventario
-- ---------------------------------------------------------------------

-- Categorías del catálogo: hogar, vehículos, protección personal y emergencias.
CREATE TABLE categoria_producto (
  id_categoria             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la categoría (autoincremental).',
  nombre                   VARCHAR(60) NOT NULL COMMENT 'Nombre de la categoría; valor único.',
  descripcion              VARCHAR(255) NULL COMMENT 'Descripción de la categoría.',
  estado                   ENUM('activa', 'inactiva') NOT NULL DEFAULT 'activa' COMMENT 'Eliminación lógica (RN-10 y RN-11).',
  CONSTRAINT pk_categoria_producto PRIMARY KEY (id_categoria),
  CONSTRAINT uq_categoria_producto_nombre UNIQUE (nombre)
) ENGINE=InnoDB COMMENT='Categorías del catálogo: hogar, vehículos, protección personal y emergencias.';

-- Productos del catálogo.
CREATE TABLE producto (
  id_producto              INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del producto (autoincremental).',
  id_categoria             INT NOT NULL COMMENT 'Categoría del producto; referencia a categoria_producto.id_categoria.',
  sku                      VARCHAR(30) NOT NULL COMMENT 'Código interno del producto; valor único.',
  nombre                   VARCHAR(120) NOT NULL COMMENT 'Nombre comercial del producto.',
  descripcion              TEXT NULL COMMENT 'Descripción y características del producto.',
  precio                   DECIMAL(12,2) NOT NULL COMMENT 'Precio de venta en pesos; mayor que cero (RN-05).',
  imagen_url               VARCHAR(255) NULL COMMENT 'Ruta de la imagen principal.',
  estado                   ENUM('activo', 'inactivo') NOT NULL DEFAULT 'activo' COMMENT 'Eliminación lógica (RN-10).',
  fecha_registro           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de registro del producto.',
  CONSTRAINT pk_producto PRIMARY KEY (id_producto),
  CONSTRAINT uq_producto_sku UNIQUE (sku),
  CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria_producto (id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_producto_precio CHECK (precio > 0)
) ENGINE=InnoDB COMMENT='Productos del catálogo.';

-- Existencias actuales de cada producto (una fila por producto).
CREATE TABLE inventario (
  id_inventario            INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del inventario (autoincremental).',
  id_producto              INT NOT NULL COMMENT 'Producto; referencia a producto.id_producto; valor único (relación uno a uno).',
  stock_actual             INT NOT NULL DEFAULT 0 COMMENT 'Unidades disponibles; nunca negativas (RN-05).',
  stock_minimo             INT NOT NULL DEFAULT 5 COMMENT 'Unidades mínimas para la alerta de existencias bajas.',
  fecha_actualizacion      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha y hora del último cambio.',
  CONSTRAINT pk_inventario PRIMARY KEY (id_inventario),
  CONSTRAINT uq_inventario_id_producto UNIQUE (id_producto),
  CONSTRAINT fk_inventario_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_inventario_stock_actual CHECK (stock_actual >= 0),
  CONSTRAINT ck_inventario_stock_minimo CHECK (stock_minimo >= 0)
) ENGINE=InnoDB COMMENT='Existencias actuales de cada producto (una fila por producto).';

-- ---------------------------------------------------------------------
-- Módulo 3. Ventas y pedidos
-- ---------------------------------------------------------------------

-- Pedidos generados a partir del carrito.
CREATE TABLE pedido (
  id_pedido                BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del pedido (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Cliente que hizo el pedido; referencia a usuario.id_usuario.',
  numero_pedido            VARCHAR(20) NOT NULL COMMENT 'Número del pedido que ve el cliente; valor único.',
  subtotal                 DECIMAL(12,2) NOT NULL COMMENT 'Suma de los productos.',
  impuestos                DECIMAL(12,2) NOT NULL COMMENT 'Valor del IVA.',
  costo_envio              DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT 'Valor del envío.',
  total                    DECIMAL(12,2) NOT NULL COMMENT 'Total a pagar: subtotal + impuestos + costo de envío.',
  direccion_envio          VARCHAR(200) NOT NULL COMMENT 'Dirección de entrega del pedido.',
  estado                   ENUM('pendiente_pago', 'pago_confirmado', 'en_preparacion', 'enviado', 'entregado', 'cancelado') NOT NULL DEFAULT 'pendiente_pago' COMMENT 'Estado del pedido (RF-42); inicia en pendiente de pago (RN-07).',
  fecha_pedido             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de creación del pedido.',
  fecha_entrega_estimada   DATE NULL COMMENT 'Fecha estimada de entrega.',
  CONSTRAINT pk_pedido PRIMARY KEY (id_pedido),
  CONSTRAINT uq_pedido_numero_pedido UNIQUE (numero_pedido),
  CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_pedido_subtotal CHECK (subtotal >= 0),
  CONSTRAINT ck_pedido_impuestos CHECK (impuestos >= 0),
  CONSTRAINT ck_pedido_costo_envio CHECK (costo_envio >= 0),
  CONSTRAINT ck_pedido_1 CHECK (total = subtotal + impuestos + costo_envio)
) ENGINE=InnoDB COMMENT='Pedidos generados a partir del carrito.';

-- Productos, cantidades y precios de cada pedido.
CREATE TABLE detalle_pedido (
  id_detalle               BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del detalle (autoincremental).',
  id_pedido                BIGINT NOT NULL COMMENT 'Pedido; referencia a pedido.id_pedido.',
  id_producto              INT NOT NULL COMMENT 'Producto comprado; referencia a producto.id_producto.',
  cantidad                 INT NOT NULL COMMENT 'Unidades compradas; mayor que cero.',
  precio_unitario          DECIMAL(12,2) NOT NULL COMMENT 'Precio cobrado por unidad.',
  subtotal                 DECIMAL(12,2) NOT NULL COMMENT 'Cantidad por precio unitario.',
  CONSTRAINT pk_detalle_pedido PRIMARY KEY (id_detalle),
  CONSTRAINT uq_pedido_producto UNIQUE (id_pedido, id_producto),
  CONSTRAINT fk_detalle_pedido_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_pedido_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_detalle_pedido_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_detalle_pedido_precio_unitario CHECK (precio_unitario > 0),
  CONSTRAINT ck_detalle_pedido_1 CHECK (subtotal = cantidad * precio_unitario)
) ENGINE=InnoDB COMMENT='Productos, cantidades y precios de cada pedido.';

-- ---------------------------------------------------------------------
-- Módulo 2. Productos e inventario
-- ---------------------------------------------------------------------

-- Entradas, salidas y ajustes de inventario.
CREATE TABLE movimiento_inventario (
  id_movimiento            BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del movimiento (autoincremental).',
  id_producto              INT NOT NULL COMMENT 'Producto afectado; referencia a producto.id_producto.',
  id_usuario               INT NULL COMMENT 'Responsable; nulo si el movimiento es automático (venta o cancelación).',
  id_pedido                BIGINT NULL COMMENT 'Pedido que originó el movimiento, si aplica.',
  tipo                     ENUM('entrada', 'salida', 'ajuste') NOT NULL COMMENT 'Tipo de movimiento.',
  cantidad                 INT NOT NULL COMMENT 'Unidades movidas; mayor que cero.',
  motivo                   VARCHAR(160) NULL COMMENT 'Motivo del movimiento.',
  fecha                    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora del movimiento.',
  CONSTRAINT pk_movimiento_inventario PRIMARY KEY (id_movimiento),
  CONSTRAINT fk_movimiento_inventario_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_movimiento_inventario_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_movimiento_inventario_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT ck_movimiento_inventario_cantidad CHECK (cantidad > 0)
) ENGINE=InnoDB COMMENT='Entradas, salidas y ajustes de inventario.';

-- ---------------------------------------------------------------------
-- Módulo 3. Ventas y pedidos
-- ---------------------------------------------------------------------

-- Carrito de compras de cada cliente.
CREATE TABLE carrito (
  id_carrito               BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del carrito (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Cliente dueño del carrito; referencia a usuario.id_usuario.',
  estado                   ENUM('abierto', 'convertido', 'abandonado') NOT NULL DEFAULT 'abierto' COMMENT 'Estado del carrito; pasa a convertido al generar el pedido.',
  fecha_actualizacion      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha y hora del último cambio.',
  CONSTRAINT pk_carrito PRIMARY KEY (id_carrito),
  CONSTRAINT fk_carrito_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Carrito de compras de cada cliente.';

-- Productos agregados a cada carrito.
CREATE TABLE carrito_item (
  id_item                  BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del ítem (autoincremental).',
  id_carrito               BIGINT NOT NULL COMMENT 'Carrito; referencia a carrito.id_carrito.',
  id_producto              INT NOT NULL COMMENT 'Producto agregado; referencia a producto.id_producto.',
  cantidad                 INT NOT NULL DEFAULT 1 COMMENT 'Unidades; mayor que cero.',
  precio_unitario          DECIMAL(12,2) NOT NULL COMMENT 'Precio del producto al agregarlo al carrito.',
  CONSTRAINT pk_carrito_item PRIMARY KEY (id_item),
  CONSTRAINT uq_carrito_producto UNIQUE (id_carrito, id_producto),
  CONSTRAINT fk_carrito_item_carrito FOREIGN KEY (id_carrito) REFERENCES carrito (id_carrito) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_carrito_item_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_carrito_item_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_carrito_item_precio_unitario CHECK (precio_unitario > 0)
) ENGINE=InnoDB COMMENT='Productos agregados a cada carrito.';

-- Pagos registrados con la respuesta de la pasarela.
CREATE TABLE pago (
  id_pago                  BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del pago (autoincremental).',
  id_pedido                BIGINT NOT NULL COMMENT 'Pedido pagado; referencia a pedido.id_pedido.',
  numero_transaccion       VARCHAR(40) NOT NULL COMMENT 'Número de la transacción en la pasarela; valor único.',
  metodo                   ENUM('pse', 'tarjeta_debito', 'tarjeta_credito', 'billetera') NOT NULL COMMENT 'Método de pago elegido (RF-40).',
  referencia_pasarela      VARCHAR(80) NULL COMMENT 'Referencia que devuelve la pasarela.',
  monto                    DECIMAL(12,2) NOT NULL COMMENT 'Valor pagado; mayor que cero.',
  estado                   ENUM('pendiente', 'aprobado', 'rechazado', 'reembolsado') NOT NULL DEFAULT 'pendiente' COMMENT 'Resultado del pago.',
  fecha_pago               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la transacción.',
  CONSTRAINT pk_pago PRIMARY KEY (id_pago),
  CONSTRAINT uq_pago_numero_transaccion UNIQUE (numero_transaccion),
  CONSTRAINT fk_pago_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_pago_monto CHECK (monto > 0)
) ENGINE=InnoDB COMMENT='Pagos registrados con la respuesta de la pasarela.';

-- Comprobante de compra de cada pedido pagado.
CREATE TABLE comprobante (
  id_comprobante           BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del comprobante (autoincremental).',
  id_pedido                BIGINT NOT NULL COMMENT 'Pedido; referencia a pedido.id_pedido; valor único (un comprobante por pedido).',
  numero                   VARCHAR(30) NOT NULL COMMENT 'Número consecutivo del comprobante; valor único.',
  url_pdf                  VARCHAR(255) NULL COMMENT 'Ruta del archivo PDF generado.',
  fecha_emision            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de emisión.',
  CONSTRAINT pk_comprobante PRIMARY KEY (id_comprobante),
  CONSTRAINT uq_comprobante_id_pedido UNIQUE (id_pedido),
  CONSTRAINT uq_comprobante_numero UNIQUE (numero),
  CONSTRAINT fk_comprobante_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Comprobante de compra de cada pedido pagado.';

-- ---------------------------------------------------------------------
-- Módulo 4. Administración y analítica
-- ---------------------------------------------------------------------

-- Parámetros configurables: IVA, costo de envío, métodos de pago habilitados, entre otros.
CREATE TABLE parametro_sistema (
  id_parametro             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del parámetro (autoincremental).',
  clave                    VARCHAR(60) NOT NULL COMMENT 'Nombre del parámetro; valor único.',
  valor                    VARCHAR(255) NOT NULL COMMENT 'Valor configurado.',
  descripcion              VARCHAR(255) NULL COMMENT 'Para qué sirve el parámetro.',
  fecha_actualizacion      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha y hora del último cambio.',
  CONSTRAINT pk_parametro_sistema PRIMARY KEY (id_parametro),
  CONSTRAINT uq_parametro_sistema_clave UNIQUE (clave)
) ENGINE=InnoDB COMMENT='Parámetros configurables: IVA, costo de envío, métodos de pago habilitados, entre otros.';

-- Guías de compra, preguntas frecuentes, términos y políticas publicados.
CREATE TABLE contenido_informativo (
  id_contenido             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del contenido (autoincremental).',
  tipo                     ENUM('guia', 'faq', 'terminos', 'politica_privacidad', 'politica_datos') NOT NULL COMMENT 'Tipo de contenido.',
  titulo                   VARCHAR(160) NOT NULL COMMENT 'Título del contenido.',
  cuerpo                   TEXT NOT NULL COMMENT 'Texto del contenido.',
  version                  VARCHAR(10) NOT NULL DEFAULT '1.0' COMMENT 'Versión publicada (por ejemplo, 1.0).',
  aceptacion_obligatoria   TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Indica si los usuarios deben aceptar esta versión.',
  estado                   ENUM('borrador', 'publicado', 'archivado') NOT NULL DEFAULT 'borrador' COMMENT 'Estado de publicación.',
  fecha_publicacion        DATETIME NULL COMMENT 'Fecha y hora de publicación.',
  CONSTRAINT pk_contenido_informativo PRIMARY KEY (id_contenido),
  CONSTRAINT ck_contenido_informativo_aceptacion_obligatoria CHECK (aceptacion_obligatoria IN (0, 1))
) ENGINE=InnoDB COMMENT='Guías de compra, preguntas frecuentes, términos y políticas publicados.';

-- Registro de qué versión de los términos y políticas aceptó cada usuario.
CREATE TABLE aceptacion_terminos (
  id_aceptacion            BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la aceptación (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Usuario que aceptó; referencia a usuario.id_usuario.',
  id_contenido             INT NOT NULL COMMENT 'Términos o política aceptada; referencia a contenido_informativo.id_contenido.',
  fecha_aceptacion         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la aceptación.',
  direccion_ip             VARCHAR(45) NULL COMMENT 'Dirección IP desde la que aceptó.',
  CONSTRAINT pk_aceptacion_terminos PRIMARY KEY (id_aceptacion),
  CONSTRAINT uq_usuario_contenido UNIQUE (id_usuario, id_contenido),
  CONSTRAINT fk_aceptacion_terminos_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_aceptacion_terminos_contenido FOREIGN KEY (id_contenido) REFERENCES contenido_informativo (id_contenido) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Registro de qué versión de los términos y políticas aceptó cada usuario.';

-- Notificaciones enviadas a los clientes: estado del pedido, promociones y avisos.
CREATE TABLE notificacion (
  id_notificacion          BIGINT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la notificación (autoincremental).',
  id_usuario               INT NULL COMMENT 'Cliente destinatario; nulo si es para todos los clientes.',
  tipo                     ENUM('pedido', 'promocion', 'nuevo_producto', 'aviso') NOT NULL COMMENT 'Tipo de notificación.',
  canal                    ENUM('correo', 'push') NOT NULL COMMENT 'Canal de envío.',
  titulo                   VARCHAR(120) NOT NULL COMMENT 'Título de la notificación.',
  mensaje                  TEXT NOT NULL COMMENT 'Contenido de la notificación.',
  estado                   ENUM('borrador', 'enviada', 'fallida') NOT NULL DEFAULT 'borrador' COMMENT 'Resultado del envío.',
  fecha_envio              DATETIME NULL COMMENT 'Fecha y hora de envío.',
  CONSTRAINT pk_notificacion PRIMARY KEY (id_notificacion),
  CONSTRAINT fk_notificacion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Notificaciones enviadas a los clientes: estado del pedido, promociones y avisos.';

-- Qué notificaciones quiere recibir cada cliente y por qué canal.
CREATE TABLE preferencia_notificacion (
  id_preferencia           INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la preferencia (autoincremental).',
  id_usuario               INT NOT NULL COMMENT 'Cliente; referencia a usuario.id_usuario.',
  tipo                     ENUM('pedido', 'promocion', 'nuevo_producto', 'aviso') NOT NULL COMMENT 'Tipo de notificación.',
  canal                    ENUM('correo', 'push') NOT NULL COMMENT 'Canal de envío.',
  activa                   TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Indica si el cliente quiere recibirla.',
  CONSTRAINT pk_preferencia_notificacion PRIMARY KEY (id_preferencia),
  CONSTRAINT uq_preferencia UNIQUE (id_usuario, tipo, canal),
  CONSTRAINT fk_preferencia_notificacion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT ck_preferencia_notificacion_activa CHECK (activa IN (0, 1))
) ENGINE=InnoDB COMMENT='Qué notificaciones quiere recibir cada cliente y por qué canal.';

-- Copias de respaldo generadas y restauradas.
CREATE TABLE copia_respaldo (
  id_respaldo              INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la copia (autoincremental).',
  id_usuario               INT NULL COMMENT 'Administrador responsable; nulo si la copia es programada.',
  nombre_archivo           VARCHAR(160) NOT NULL COMMENT 'Nombre del archivo de la copia; valor único.',
  tamano_mb                DECIMAL(10,2) NULL COMMENT 'Tamaño del archivo en MB.',
  origen                   ENUM('manual', 'programada') NOT NULL COMMENT 'Si la copia fue manual o programada.',
  estado                   ENUM('generada', 'restaurada', 'fallida') NOT NULL COMMENT 'Resultado de la copia.',
  fecha                    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la copia.',
  CONSTRAINT pk_copia_respaldo PRIMARY KEY (id_respaldo),
  CONSTRAINT uq_copia_respaldo_nombre_archivo UNIQUE (nombre_archivo),
  CONSTRAINT fk_copia_respaldo_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT ck_copia_respaldo_tamano_mb CHECK (tamano_mb >= 0)
) ENGINE=InnoDB COMMENT='Copias de respaldo generadas y restauradas.';

-- ---------------------------------------------------------------------
-- Índices para las búsquedas y los filtros más frecuentes (RF-34 y RF-49)
-- ---------------------------------------------------------------------
CREATE INDEX ix_producto_nombre ON producto (nombre);
CREATE INDEX ix_producto_estado ON producto (estado, id_categoria);
CREATE INDEX ix_pedido_estado_fecha ON pedido (estado, fecha_pedido);
CREATE INDEX ix_auditoria_entidad ON auditoria (entidad, id_entidad);
CREATE INDEX ix_auditoria_fecha ON auditoria (fecha_hora);
