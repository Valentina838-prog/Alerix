-- =====================================================================
-- ALERIX – Datos de ejemplo para probar la base de datos
-- Los nombres, correos y valores son ficticios.
-- =====================================================================
USE alerix;

INSERT INTO rol (nombre, descripcion) VALUES
 ('Cliente', 'Compra desde la página web y la aplicación móvil'),
 ('Empleado', 'Gestiona productos, inventario y pedidos según sus permisos'),
 ('Administrador', 'Acceso total a la administración de la tienda');

INSERT INTO permiso (codigo, modulo, descripcion) VALUES
 ('productos.ver', 'Productos e inventario', 'Consultar productos'),
 ('productos.editar', 'Productos e inventario', 'Registrar y actualizar productos'),
 ('inventario.editar', 'Productos e inventario', 'Registrar movimientos de inventario'),
 ('pedidos.ver', 'Ventas y pedidos', 'Consultar pedidos'),
 ('pedidos.estado', 'Ventas y pedidos', 'Cambiar el estado de los pedidos'),
 ('usuarios.gestionar', 'Administración', 'Gestionar usuarios, roles y permisos'),
 ('reportes.ver', 'Administración', 'Consultar indicadores y reportes'),
 ('sistema.configurar', 'Administración', 'Configurar parámetros y respaldos');

INSERT INTO rol_permiso (id_rol, id_permiso) VALUES
 (2,1),(2,2),(2,3),(2,4),(2,5),
 (3,1),(3,2),(3,3),(3,4),(3,5),(3,6),(3,7),(3,8);

INSERT INTO usuario (id_rol, nombres, apellidos, tipo_documento, numero_documento, fecha_nacimiento, correo, telefono,
                     contrasena_hash, direccion_entrega, barrio, estado, fecha_registro, fecha_activacion) VALUES
 (3, 'Andrea', 'Gómez Pardo', 'CC', '1144000001', '1990-04-12', 'admin@alerix.example', '3150000001', '$2y$12$SP7.GWTl5XJ1Erl4RzjNeO/4wF8N8bCWlbbqvY4xoDlyvMzwkDWlq', NULL, NULL, 'activo', '2026-11-02 08:00:00', '2026-11-02 08:05:00'),
 (2, 'Jorge', 'Mina Caicedo', 'CC', '1144000002', '1995-08-20', 'empleado@alerix.example', '3150000002', '$2y$12$enJ6dGSxOkkH5/m62pc/xez8tuj84ZlLcp3meBw3iLWyIXY3i3ZFW', NULL, NULL, 'activo', '2026-11-02 08:10:00', '2026-11-02 08:12:00'),
 (1, 'Laura', 'Restrepo Díaz', 'CC', '1144000003', '1998-01-30', 'laura.cliente@correo.example', '3150000003', '$2y$12$NNzH1BhEzOXD63dF/1IEaumksg7cWiFNvhZJOIxlyXNSPkPhO1Gtm', 'Calle 5 # 38-20', 'San Fernando', 'activo', '2026-11-10 19:20:00', '2026-11-10 19:25:00'),
 (1, 'Camilo', 'Ortiz Rivas', 'CC', '1144000004', '2001-06-15', 'camilo.cliente@correo.example', '3150000004', '$2y$12$iJZZ.HY7TTdVRb6kh.i/2.Yb/s2x5/L4U49RVRpbw2SdtO/XK9rg2', 'Carrera 100 # 16-30', 'Ciudad Jardín', 'pendiente', '2026-11-28 21:00:00', NULL);

INSERT INTO categoria_producto (nombre, descripcion) VALUES
 ('Seguridad para el hogar', 'Cámaras, timbres con cámara, alarmas, cerraduras y sensores'),
 ('Protección personal', 'Alarmas de bolsillo, silbatos, rastreadores GPS y bolsos antirrobo'),
 ('Seguridad para vehículos', 'Alarmas, bloqueadores de volante, candados y rastreadores'),
 ('Emergencias', 'Botiquines, extintores y kits de emergencia');

INSERT INTO producto (id_categoria, sku, nombre, descripcion, precio, imagen_url) VALUES
 (1, 'HOG-CAM-001', 'Cámara de vigilancia Wi-Fi 360°', 'Cámara para interiores con visión nocturna y detección de movimiento.', 189900.00, 'productos/hog-cam-001.jpg'),
 (1, 'HOG-TIM-002', 'Timbre inteligente con cámara', 'Timbre con video, audio bidireccional y alertas al celular.', 249900.00, 'productos/hog-tim-002.jpg'),
 (1, 'HOG-SEN-003', 'Sensor de apertura para puerta y ventana', 'Sensor magnético con alarma de 110 dB.', 45900.00, 'productos/hog-sen-003.jpg'),
 (2, 'PER-ALA-001', 'Alarma personal de bolsillo', 'Alarma de 130 dB con linterna LED y llavero.', 39900.00, 'productos/per-ala-001.jpg'),
 (2, 'PER-GPS-002', 'Rastreador GPS personal', 'Rastreador con botón de emergencia y aplicación.', 159900.00, 'productos/per-gps-002.jpg'),
 (3, 'VEH-BLO-001', 'Bloqueador de volante', 'Bloqueador de acero con dos llaves.', 89900.00, 'productos/veh-blo-001.jpg'),
 (3, 'VEH-CAN-002', 'Candado de disco para moto', 'Candado con alarma de movimiento.', 69900.00, 'productos/veh-can-002.jpg'),
 (4, 'EME-BOT-001', 'Botiquín de primeros auxilios', 'Botiquín de 100 piezas para el hogar o el vehículo.', 79900.00, 'productos/eme-bot-001.jpg');

INSERT INTO inventario (id_producto, stock_actual, stock_minimo) VALUES
 (1, 22, 5), (2, 12, 5), (3, 40, 10), (4, 58, 10), (5, 4, 5), (6, 15, 5), (7, 19, 5), (8, 30, 8);

INSERT INTO parametro_sistema (clave, valor, descripcion) VALUES
 ('iva_porcentaje', '19', 'Porcentaje de IVA aplicado a los pedidos'),
 ('costo_envio_cali', '12000', 'Costo de envío dentro de Cali'),
 ('metodos_pago_activos', 'pse,tarjeta_debito,tarjeta_credito,billetera', 'Métodos de pago habilitados en la pasarela'),
 ('intentos_maximos', '5', 'Intentos de inicio de sesión antes del bloqueo'),
 ('minutos_bloqueo', '15', 'Duración del bloqueo temporal de la cuenta');

INSERT INTO contenido_informativo (tipo, titulo, cuerpo, version, aceptacion_obligatoria, estado, fecha_publicacion) VALUES
 ('terminos', 'Términos y condiciones de uso', 'Condiciones de compra y uso de la tienda ALERIX.', '1.0', 1, 'publicado', '2026-11-01 00:00:00'),
 ('politica_datos', 'Política de tratamiento de datos personales', 'Tratamiento de datos según la Ley 1581 de 2012.', '1.0', 1, 'publicado', '2026-11-01 00:00:00'),
 ('faq', '¿Cuánto tarda el envío?', 'Los pedidos dentro de Cali se entregan en uno a tres días hábiles.', '1.0', 0, 'publicado', '2026-11-01 00:00:00'),
 ('guia', 'Cómo elegir una cámara de vigilancia', 'Recomendaciones para elegir la cámara según el espacio.', '1.0', 0, 'publicado', '2026-11-01 00:00:00');

INSERT INTO aceptacion_terminos (id_usuario, id_contenido, fecha_aceptacion) VALUES
 (3, 1, '2026-11-10 19:20:00'), (3, 2, '2026-11-10 19:20:00'),
 (4, 1, '2026-11-28 21:00:00'), (4, 2, '2026-11-28 21:00:00');

INSERT INTO token_verificacion (id_usuario, tipo, token_hash, fecha_creacion, fecha_expiracion, usado) VALUES
 (3, 'activacion', SHA2('ejemplo-activacion-laura', 256), '2026-11-10 19:20:00', '2026-11-11 19:20:00', 1),
 (4, 'activacion', SHA2('ejemplo-activacion-camilo', 256), '2026-11-28 21:00:00', '2026-11-29 21:00:00', 0);

INSERT INTO sesion (id_usuario, token, dispositivo, direccion_ip, recordar, fecha_inicio, fecha_fin, activa) VALUES
 (1, SHA2('ejemplo-sesion-1', 256), 'ALERIX Escritorio · Windows 11', '127.0.0.1', 0, '2026-11-30 08:00:00', '2026-11-30 12:00:00', 0),
 (3, SHA2('ejemplo-sesion-2', 256), 'ALERIX Móvil · Android 14', '127.0.0.1', 1, '2026-12-01 18:30:00', NULL, 1);

INSERT INTO carrito (id_usuario, estado) VALUES (3, 'convertido'), (3, 'convertido'), (3, 'abierto');
INSERT INTO carrito_item (id_carrito, id_producto, cantidad, precio_unitario) VALUES
 (1, 1, 1, 189900.00), (1, 4, 2, 39900.00),
 (2, 6, 1, 89900.00),
 (3, 8, 1, 79900.00);

-- Pedido 1: pagado y entregado. Pedido 2: pendiente de pago.
INSERT INTO pedido (id_usuario, numero_pedido, subtotal, impuestos, costo_envio, total, direccion_envio, estado, fecha_pedido, fecha_entrega_estimada) VALUES
 (3, 'ALX-2026-000001', 269700.00, 51243.00, 12000.00, 332943.00, 'Calle 5 # 38-20, San Fernando, Cali', 'entregado', '2026-12-01 18:40:00', '2026-12-03'),
 (3, 'ALX-2026-000002', 89900.00, 17081.00, 12000.00, 118981.00, 'Calle 5 # 38-20, San Fernando, Cali', 'pendiente_pago', '2026-12-02 20:15:00', NULL);

INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
 (1, 1, 1, 189900.00, 189900.00),
 (1, 4, 2, 39900.00, 79800.00),
 (2, 6, 1, 89900.00, 89900.00);

INSERT INTO pago (id_pedido, numero_transaccion, metodo, referencia_pasarela, monto, estado, fecha_pago) VALUES
 (1, 'TRX-PRUEBA-0001', 'pse', 'REF-PRUEBA-7781', 332943.00, 'aprobado', '2026-12-01 18:43:00');

INSERT INTO comprobante (id_pedido, numero, url_pdf, fecha_emision) VALUES
 (1, 'CMP-000001', 'comprobantes/CMP-000001.pdf', '2026-12-01 18:43:10');

INSERT INTO movimiento_inventario (id_producto, id_usuario, id_pedido, tipo, cantidad, motivo, fecha) VALUES
 (1, 2, NULL, 'entrada', 23, 'Compra al proveedor', '2026-11-20 10:00:00'),
 (4, 2, NULL, 'entrada', 60, 'Compra al proveedor', '2026-11-20 10:05:00'),
 (1, NULL, 1, 'salida', 1, 'Venta del pedido ALX-2026-000001', '2026-12-01 18:43:00'),
 (4, NULL, 1, 'salida', 2, 'Venta del pedido ALX-2026-000001', '2026-12-01 18:43:00');

INSERT INTO auditoria (id_usuario, modulo, accion, entidad, id_entidad, valor_anterior, valor_nuevo, direccion_ip, fecha_hora) VALUES
 (3, 'Usuarios', 'acceder', 'sesion', 2, NULL, 'Inicio de sesión exitoso', '127.0.0.1', '2026-12-01 18:30:00'),
 (NULL, 'Ventas', 'cambiar_estado', 'pedido', 1, 'pendiente_pago', 'pago_confirmado', NULL, '2026-12-01 18:43:00'),
 (2, 'Ventas', 'cambiar_estado', 'pedido', 1, 'pago_confirmado', 'en_preparacion', '127.0.0.1', '2026-12-02 08:30:00'),
 (2, 'Ventas', 'cambiar_estado', 'pedido', 1, 'en_preparacion', 'enviado', '127.0.0.1', '2026-12-02 14:00:00'),
 (2, 'Ventas', 'cambiar_estado', 'pedido', 1, 'enviado', 'entregado', '127.0.0.1', '2026-12-03 11:20:00');

INSERT INTO notificacion (id_usuario, tipo, canal, titulo, mensaje, estado, fecha_envio) VALUES
 (3, 'pedido', 'correo', 'Tu pedido fue entregado', 'El pedido ALX-2026-000001 fue entregado.', 'enviada', '2026-12-03 11:21:00'),
 (NULL, 'promocion', 'push', 'Semana de la seguridad en casa', '10 % de descuento en cámaras de vigilancia.', 'borrador', NULL);

INSERT INTO preferencia_notificacion (id_usuario, tipo, canal, activa) VALUES
 (3, 'pedido', 'correo', 1), (3, 'promocion', 'push', 0);

INSERT INTO copia_respaldo (id_usuario, nombre_archivo, tamano_mb, origen, estado, fecha) VALUES
 (NULL, 'alerix_2026-12-01_0200.sql.gz', 2.35, 'programada', 'generada', '2026-12-01 02:00:00'),
 (1, 'alerix_2026-12-02_1730.sql.gz', 2.41, 'manual', 'generada', '2026-12-02 17:30:00');
