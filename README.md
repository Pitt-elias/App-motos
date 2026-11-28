# App-motos
# 🏍️ App Motos - Plataforma de Servicios Mecánicos a Domicilio

Aplicación web y móvil desarrollada en **Flutter** con backend en **Firebase** para la gestión de servicios mecánicos a domicilio, cotización de repuestos y asignación de mecánicos.

---

## 📐 Arquitectura de Entidades y Modelo de Datos

### 1. `Usuario` (`UserModel`)
- **Descripción:** Gestiona perfiles y accesos con roles definidos (`cliente`, `mecanico`, `admin`).
- **Campos:** `id`, `nombre`, `email`, `telefono`, `rol`, `fotoUrl`, `calificacionPromedio`, `fechaRegistro`.

### 2. `Vehiculo` (`VehiculoModel`)
- **Descripción:** Motos vinculadas a la cuenta de cada cliente.
- **Campos:** `id`, `clienteId`, `marca`, `modelo`, `cilindraje`, `placa`, `anio`, `notasEspeciales`.

### 3. `Servicio` (`ServicioModel`)
- **Descripción:** Oferta del catálogo dividida por categorías técnicas.
- **Categorías:** 
  - Frenos
  - Escape
  - Suspensión y estructura
  - Carrocería y accesorios
  - Sistema eléctrico e iluminación
- **Campos:** `id`, `titulo`, `descripcion`, `precioBase`, `categoria`, `duracionEstimadaMinutos`, `variaPorCilindraje`.

### 4. `SolicitudServicio` (`SolicitudServicioModel`)
- **Descripción:** Transacción/Reserva central de la app.
- **Estados:** `solicitado` ➔ `cotizando` ➔ `cotizado` ➔ `agendado` ➔ `en_camino` ➔ `en_proceso` ➔ `completado` | `cancelado`.
- **Campos:** `id`, `clienteId`, `vehiculoId`, `mecanicoId`, `serviciosSeleccionadosIds`, `fechaVisita`, `franjaHoraria`, `direccionTexto`, `latitud`, `longitud`, `estado`, `metodoPago`, `estadoPago`, `montoServicios`, `montoRepuestos`, `montoTotal`, `desgloseCotizacion`, `fechaCreacion`.

### 5. `FichaPostServicio` (`FichaPostServicioModel`)
- **Descripción:** Reporte técnico del mecánico para garantía y soporte.
- **Campos:** `id`, `solicitudId`, `mecanicoId`, `checklistCompletado`, `imagenesSoporteUrls`, `observacionesTecnicas`, `fechaRegistro`.

### 6. `Calificacion` (`CalificacionModel`)
- **Descripción:** Reseñas bidireccionales entre cliente y mecánico.
- **Campos:** `id`, `solicitudId`, `evaluadorId`, `evaluadoId`, `puntuacion`, `comentario`, `tipo`, `fecha`.

### 7. `FranjaHoraria` (`FranjaHorariaModel`)
- **Descripción:** Control de cupos y disponibilidad para visitas a domicilio.
- **Campos:** `id`, `fecha`, `horaInicio`, `horaFin`, `disponible`, `maxCupos`.

---

## 🔗 Relaciones entre Entidades

- **Usuario (Cliente) ➔ Vehiculo (1 : N):**
  Un `Usuario` (con rol cliente) puede registrar uno o múltiples `Vehiculos` en su perfil. Cada `Vehiculo` pertenece a un único `clienteId`.

- **Usuario (Cliente) ➔ SolicitudServicio (1 : N):**
  Un `Usuario` puede realizar múltiples `SolicitudesServicio`.

- **Vehiculo ➔ SolicitudServicio (1 : N):**
  Un `Vehiculo` puede asociarse a varias `SolicitudesServicio` a lo largo del tiempo.

- **Usuario (Mecánico) ➔ SolicitudServicio (1 : N):**
  Un `Usuario` (con rol mecánico) puede atender múltiples `SolicitudesServicio`. El `mecanicoId` en la solicitud se asigna tras la cotización.

- **Servicio ➔ SolicitudServicio (N : N):**
  Una `SolicitudServicio` puede contener múltiples `Servicios` seleccionados del catálogo (guardados en `serviciosSeleccionadosIds`). A su vez, un `Servicio` puede estar presente en muchas solicitudes.

- **SolicitudServicio ➔ FichaPostServicio (1 : 1):**
  Cada `SolicitudServicio` completada genera exactamente una `FichaPostServicio` de soporte técnico redactada por el mecánico.

- **SolicitudServicio ➔ Calificacion (1 : N / Max 2):**
  Cada `SolicitudServicio` puede tener hasta 2 `Calificaciones`: una emitida por el cliente hacia el mecánico y otra emitida por el mecánico hacia el cliente.

- **FranjaHoraria ➔ SolicitudServicio (1 : N):**
  Una `FranjaHoraria` en un día determinado puede alojar varias `SolicitudesServicio` según su capacidad máxima (`maxCupos`).

---

## 🔄 Flujo Principal de Trabajo
1. **Cliente:** Explora el catálogo, selecciona servicios, registra su moto y elige fecha/franja horaria.
2. **Redirección / Cotización:** La solicitud llega al Administrador (vía WhatsApp/Dashboard Admin) para cotizar repuestos específicos.
3. **Aprobación:** El cliente consulta el desglose de precios en la app y aprueba el monto total.
4. **Ejecución:** Se asigna un mecánico, quien realiza la visita, llena el *Checklist* y sube fotos de evidencia a la *Ficha Post Servicio*.
5. **Cierre:** Pago (efectivo o pasarela) y calificación bidireccional.

git clone https://github.com/flutter/flutter.git -b stable --depth 1 $HOME/flutter
export PATH="$HOME/flutter/bin:$PATH"
flutter --version

flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080