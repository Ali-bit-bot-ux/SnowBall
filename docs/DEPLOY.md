# Сборка и публикация SnowBall

## Как обновить сборку

Установи шаблоны экспорта Godot **4.7.2** через **Editor → Manage Export Templates**. В корне проекта запусти команду в Bash. На Windows можно открыть **Git Bash** прямо в папке проекта.

```bash
bash scripts/build_web.sh
```

Если Godot не добавлен в PATH, укажи путь к исполняемому файлу. Пример для Git Bash на Windows:

```bash
GODOT_BIN="/c/Tools/Godot_v4.7.2-stable_win64_console.exe" bash scripts/build_web.sh
```

Скрипт импортирует проект, экспортирует однопоточную Web-сборку, проверяет её файлы и размер, затем заменяет содержимое `web/`, сохраняя `vercel.json`. После локального запуска закоммить обновлённую `web/` и отправь её в основную ветку. Подключённый к Git Vercel обработает новый коммит автоматически.

## Первый деплой на Vercel

1. Отправь проект с готовой папкой `web/` в GitHub. В Vercel открой **Add New… → Project → Import** и выбери этот репозиторий.
2. Выбери **Root Directory → web**, **Framework Preset → Other** и **Output Directory → .**. Для **Build Command** оставь пустое значение. Vercel раздаёт уже готовые файлы.
3. Нажми **Deploy**. Открой выданный адрес, нажми «Играть» и подставь публичный URL вместо `[LINK_VERCEL]` в [README](../README.md).
4. Для проверки кэша открой **DevTools → Network**, обнови страницу и проверь `Cache-Control` и `Content-Type` у документа, WASM и PCK.

`web/vercel.json` задаёт чистые URL и правила для кэша и MIME-типов. Для игры открывай корень домена. При прямом вводе адреса с расширением `.html` Vercel применяет стандартное перенаправление cleanUrls на чистый URL. [Документация Vercel](https://vercel.com/docs/project-configuration/vercel-json)

## Запасная публикация на GitHub Pages

1. Отправь проект в GitHub через Git. Проверь, что в корне репозитория лежат `project.godot` и `.github/workflows/pages.yml`.
2. Сохрани файлы в ветке по умолчанию (обычно `main`). Если работаешь через pull request, сначала объедини его.
3. Открой **Settings → Pages → Build and deployment → Source** и выбери **GitHub Actions**.
4. Открой **Actions → Publish SnowBall to GitHub Pages → Run workflow**, выбери ветку по умолчанию и нажми зелёную кнопку **Run workflow**. Workflow собирает игру и публикует архив Pages. Для следующего релиза повтори этот шаг после обновления файлов.
5. Дождись зелёного статуса задания **deploy** и открой ссылку из **Settings → Pages → Visit site**. Этот адрес можно использовать для запасной публикации.

Сборка однопоточная, работает из подпапки `/SnowBall/` и использует относительные пути к WASM и PCK. Специальные заголовки COOP/COEP не нужны. [Инструкция GitHub](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
