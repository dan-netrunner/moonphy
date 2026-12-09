<!-- Lang switch -->

[English](./README.md) · **Español**

# Moonphy — Calendario Lunar y Tarot de 1 Carta 🌙🐱

[![Sitio en Vivo](https://img.shields.io/badge/Live-moonphy.netdan.dev-F882A4?style=for-the-badge&logo=firebase&logoColor=140148)](https://moonphy.netdan.dev)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-4A339F?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Lighthouse](https://img.shields.io/badge/Lighthouse-100%2F100%2F100%2F100-16D9D1?style=for-the-badge&logo=lighthouse&logoColor=140148)](https://pagespeed.web.dev/analysis?url=https%3A%2F%2Fmoonphy.netdan.dev)
[![Firebase Hosting](https://img.shields.io/badge/Hosting-Firebase%20Multi--Site-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](./firebase.json)
[![Seguridad](https://img.shields.io/badge/Security-OWASP%20Hardened-10B981?style=for-the-badge&logo=owasp&logoColor=white)](./firebase.json)
[![Licencia](https://img.shields.io/badge/Licencia-Privativa%20(Todos%20los%20derechos%20reservados)-EF4444?style=for-the-badge)](./LICENSE)
[![Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/netdan)

**Moonphy** (`moonphy.netdan.dev` — _"Viviendo entre ciclos lunares"_) es una aplicación responsiva en **Flutter Web y Móvil** de calendario lunar diario/mensual y lectura diaria de Tarot de una sola carta, con Luna fotorrealista de **NASA LRO** interactiva en 3D, efemérides oficiales de **USNO** en la hora local del usuario, soporte bilingüe **EN / ES**, temas adaptables **Moonphy Neón / Sakura Claro** y puntuación **100 / 100 / 100 / 100** en Lighthouse (móvil y desktop).

<p align="center">
  <img src="./web/og-image.png" alt="Moonphy — Calendario Lunar y Lectura de Tarot de 1 Carta" width="760" />
</p>

---

## Características Principales

- **Vista Lunar Diaria (`/`):**
  - Fase lunar actual, porcentaje de iluminación, edad lunar en días e indicador de ciclo creciente o menguante.
  - Navegación fluida día a día con botones `<` / `>`, gesto horizontal (*swipe*), flechas de teclado (`←` / `→`) y un **arco orbital circular de 5 días**.
  - **Easter Egg 3D en la Luna:** agarra y arrastra la Luna fotorrealista de NASA LRO en cualquier dirección — gira suavemente sobre una malla esférica 3D (`canvas.drawVertices`) y permanece donde la dejes (`SharedPreferences`), manteniendo intacto el sombreado astronómico real de la fase.
- **Calendario Lunar Mensual (`/calendar`):**
  - Cuadrícula completa de 28 / 29 / 30 / 31 días (con soporte para años bisiestos) y discos lunares estilizados para cada fecha.
  - Tarjetas con los hitos lunares del mes (Luna Nueva, Cuarto Creciente, Luna Llena, Cuarto Menguante) convertidos automáticamente a la **zona horaria local del usuario** (sin UTC).
- **Lectura Diaria de Tarot de 1 Carta ("Ver mi futuro"):**
  - Conectado a [`tarotapi.dev`](https://tarotapi.dev/) con las 78 cartas Rider-Waite-Smith mapeadas a sus ilustraciones, posición derecha o invertida (rotada 180° cuando sale invertida), significados y descripción completa.
  - Traducción automática de títulos, significados y descripciones acorde al idioma activo (`EN`, `ES`, `PT`, `FR`).
- **Experiencia Bilingüe y Tema Adaptable:**
  - Detecta automáticamente el idioma del navegador/dispositivo y el tema del sistema (`ThemeMode.system`).
  - Selector discreto **`ES / EN`** y selector de tema **`Sistema | Claro | Oscuro`** persistidos en `SharedPreferences`.
  - Selección de texto habilitada (`SelectionArea`) en todas las vistas y dentro del diálogo de Tarot.
- **Rutas Limpias y Página `/about`:**
  - Enrutamiento web nativo sin `#` (`/`, `/calendar`, `/about`) mediante `usePathUrlStrategy`.
- **Rendimiento 100/100, Seguridad OWASP y Descubrimiento Agéntico:**
  - App Shell HTML/CSS astronómico instantáneo (`< 0.5 s` de pintado inicial con cálculo Jean Meeus + `moon_lro.webp`) e hidratación progresiva de Flutter Web ante la primera interacción.
  - Cabeceras de seguridad OWASP (`HSTS preload`, `CSP`, `COOP`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`).
  - SEO y descubrimiento agéntico completo: `robots.txt`, `sitemap.xml`, `llms.txt`, JSON-LD `WebApplication` y manifiesto **ARD** validado en [`/.well-known/ard.json`](./web/.well-known/ard.json).
  - Google Analytics 4 diferido (`web/analytics-init.js`), desactivado automáticamente en `localhost`.

---

## Arquitectura y Ecosistema

| Componente | Destino / Fuente | Rol |
| --- | --- | --- |
| **App Web & Móvil** | [dan-netrunner/moonphy](https://github.com/dan-netrunner/moonphy) (`https://moonphy.netdan.dev`) | Aplicación Flutter 3.47 desplegada en Firebase Hosting (`moonphy` multi-site) |
| **Datos Astronómicos** | [USNO Astronomical Applications API](https://aa.usno.navy.mil/data/api) + motor Jean Meeus | Hitos lunares oficiales + cálculo local instantáneo |
| **Textura Lunar** | Mosaico NASA Lunar Reconnaissance Orbiter (LRO) (`assets/images/moon_lro.webp`) | Textura WebP 512×512 de dominio público proyectada en 3D |
| **Oráculo de Tarot** | [tarotapi.dev](https://tarotapi.dev/) + mazo Rider-Waite-Smith | Tiradas aleatorias de 1 carta con significado e imagen |
| **DNS y Borde** | Cloudflare (`netdan.dev`) → Firebase Hosting (`soul-cloud-tech`) | Subdominio personalizado `moonphy.netdan.dev` con HTTPS gestionado |

---

## Desarrollo Local, Pruebas y Despliegue

```bash
# 1. Instalar dependencias
flutter pub get

# 2. Análisis estático y suite completa de pruebas (27 tests)
flutter analyze
flutter test

# 3. Ejecutar en desarrollo en Chrome
flutter run -d chrome

# 4. Compilar bundle web optimizado de producción (dart2js + source maps válidos)
flutter build web --release --source-maps -O4

# 5. Previsualizar la build de producción en local
python3 -m http.server 8181 --bind 127.0.0.1 --directory build/web

# 6. Desplegar únicamente al sitio moonphy en Firebase Hosting
firebase deploy --only hosting:moonphy --project soul-cloud-tech
```

---

## Licencia

**Licencia Privativa — Todos los derechos reservados.** Consulta [`LICENSE`](./LICENSE) para los términos completos.

Este repositorio es público únicamente con fines de consulta y portafolio. **No está permitido** copiar, modificar, alojar, distribuir ni utilizar este software ni su identidad visual sin autorización previa y por escrito del titular de los derechos.

---

<p align="center">
  © 2026 Moonphy · Made in outer space. · <a href="https://moonphy.netdan.dev">moonphy.netdan.dev</a>
</p>
