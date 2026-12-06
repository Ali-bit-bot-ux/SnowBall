# SnowBall · Караганда в снежном шаре

**[Играть](https://snowball-karaganda.vercel.app/)**

| Карагандинский двор | Центральный парк | Шахтёрская слава |
|---|---|---|
| ![Щелкунчик перед ямой в карагандинском дворе](docs/screens/level1.png) | ![Два маршрута у озера в Центральном парке](docs/screens/level2.png) | ![Мышиный король на площади «Шахтёрская слава»](docs/screens/level3.png) |

## Идея и твист

Рождественская 3D-игра по мотивам «Щелкунчика и Мышиного короля». Внутри снежного шара стоит миниатюрная Караганда. Заводной Щелкунчик сам идёт к ёлке со звездой, а игрок помогает ему менять дорогу.

**Твист — снег как игровая механика.** Наклон перемещает снег и заполняет провалы, встряска перераспределяет его, а ледок укрепляет переправу. Тем же снегом игрок засыпает мышей.

**Игровая сессия — примерно 3–5 минут.**

## Как играть

1. **Карагандинский двор.** Сдвинь снег с горки вправо, чтобы засыпать яму.
2. **Центральный парк.** Сдвинь снег вправо и заморозь его между голубыми метками. Для обхода потяни шар вверх и засыпь разрыв у золотых столбиков.
3. **Шахтёрская слава.** Засыпь Мышиного короля трижды и помоги Щелкунчику донести звезду до ёлки.

| Действие | Мышь и клавиатура | Сенсорный экран |
|---|---|---|
| Наклон | Перетаскивание с зажатой левой кнопкой | Перетаскивание пальцем |
| Встряска | Пробел | Кнопка «Встряска» |
| Ледок | Правая кнопка по снегу | Короткое касание снега |
| Повтор | R или «Заново» | «Заново» |

Жесты перед камерой есть в исходниках, в онлайн-версии отключены.

## Реализовано по ТЗ

- [x] Стартовый экран с кнопкой «Играть», подсказки в игре и первый уровень, который обучает наклону.
- [x] Законченный игровой цикл с победой, поражением, экраном результата и повтором.
- [x] Три района Караганды с разными задачами. Рождественская история и снежный твист встроены в прохождение.
- [x] Фоновая музыка и звуки ключевых действий.
- [x] Управление мышью и клавиатурой, поддержка сенсорного экрана.
- [x] Звёзды за прохождение и локальный рекорд по каждому району.
- [x] Русский, английский и казахский языки.
- [x] Web-сборка до 100 МБ, запуск в браузере с WebGL 2 без установки Godot.

## Локальный запуск

В папке `web/` запусти `py -m http.server 8001 --bind 127.0.0.1` на Windows или `python3 -m http.server 8001 --bind 127.0.0.1` на Linux и macOS. Открой [http://127.0.0.1:8001/](http://127.0.0.1:8001/) в браузере с WebGL 2.

[Обновление сборки и публикация](docs/DEPLOY.md)

## Команда

benten

Проект разработан с помощью ИИ-инструментов (OpenAI Codex).

## Источники и лицензии

| Ассет | Источник | Лицензия или статус |
|---|---|---|
| Noto Sans Regular и Noto Serif Bold | Google и участники Noto · [Noto Fonts](https://github.com/notofonts) | SIL Open Font License 1.1 · [текст лицензии](ui/fonts/LICENSE.txt) |
| Геоданные двора, парка и общего плана · [двор](docs/karaganda-footprints.geojson), [парк и площадь](docs/karaganda-park.geojson), [общий план](docs/karaganda-overview.geojson) | © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) | [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/) |
| [Карта проекта](art/karaganda_route.png) и версии [ru](art/karaganda_route_ru.png), [en](art/karaganda_route_en.png), [kk](art/karaganda_route_kk.png) | Картография SnowBall на основе OpenStreetMap | Геоданные ODbL 1.0. Авторское оформление CC BY 4.0 |
| [Фон комнаты](art/room_background.gdshader), снег, частицы, стекло, дерево и тень | Процедурное оформление SnowBall. Фон рисует тёплую комнату, синее окно с городом и снегом, гирлянду и деревянный стол | Код шейдеров MIT. Оригинальная графика CC BY 4.0 |
| Оригинальная геометрия районов, модели персонажей, шар, [эскиз](docs/screen.svg) и оформление карт | SnowBall contributors | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Геоданные OpenStreetMap распространяются по ODbL |
| Код SnowBall | SnowBall contributors | [MIT](LICENSE) |
| Движок Godot | [Godot Engine](https://godotengine.org/license/) | MIT и уведомления о компонентах движка |
| MediaPipe Tasks Vision 0.10.18 | [Google MediaPipe](https://github.com/google-ai-edge/mediapipe/tree/v0.10.18), интеграция сохранена в исходниках | [Apache 2.0 для SDK](https://github.com/google-ai-edge/mediapipe/blob/v0.10.18/LICENSE). Модель исключена из Web-релиза |

При использовании авторской графики укажи «SnowBall contributors, SnowBall» и [ссылку на CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Укажи изменения, если они есть. Для SFX, геоданных, шрифтов и сторонних записей действуют условия, указанные отдельно.

## Audio

Музыка — записи произведений Петра Ильича Чайковского из каталога Musopen, указанные как общественное достояние ([Public Domain Mark 1.0](https://creativecommons.org/publicdomain/mark/1.0/)). Игровые версии в OGG Vorbis подготовлены для непрерывного воспроизведения. Звуковые эффекты (SFX) и резервная музыка синтезированы для игры.

| Запись | Где звучит | Источник записи |
|---|---|---|
| «Танец феи Драже» · [sugar_plum.ogg](audio/music/sugar_plum.ogg) | Меню и двор | Европейский архив · [MUSOPEN_URL_1](https://musopen.org/music/2204-the-nutcracker-suite-op-71a/) |
| «Вальс цветов» · [flowers.ogg](audio/music/flowers.ogg) | Центральный парк | Европейский архив · [MUSOPEN_URL_2](https://musopen.org/music/2204-the-nutcracker-suite-op-71a/) |
| «Русский танец» (Трепак) · [russian_dance.ogg](audio/music/russian_dance.ogg) | Шахтёрская слава | Европейский архив · [MUSOPEN_URL_3](https://musopen.org/music/2204-the-nutcracker-suite-op-71a/) |

### Эффекты и резервная музыка

Оригинальные синтезированные эффекты и резервная композиция `winter_music.ogg` созданы для SnowBall.

| Файл и источник | Автор | Лицензия |
|---|---|---|
| [button.ogg](audio/button.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [defeat.ogg](audio/defeat.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [hero_buried.ogg](audio/hero_buried.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [hero_caught.ogg](audio/hero_caught.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [hero_fall.ogg](audio/hero_fall.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [king_buried.ogg](audio/king_buried.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [pit_filled.ogg](audio/pit_filled.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [shake.ogg](audio/shake.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [snow_flow.ogg](audio/snow_flow.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [star_win.ogg](audio/star_win.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [winter_music.ogg](audio/winter_music.ogg) | OpenAI Codex для SnowBall | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
