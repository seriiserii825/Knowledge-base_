# contact form 7 errors

## С чего начать

1. DevTools → Network → отправить форму → запрос `feedback` → Response → поле `status`.
   Текст на странице не помогает: у `spam` и `mail_failed` он по умолчанию одинаковый.
2. Если `mail_failed` → FluentSMTP → Email Logs → открыть письмо → Why it failed.
3. Если в логе нет записи → письмо не дошло до SMTP, смотреть вкладку Mail формы.

| status | Что значит | Где искать |
|---|---|---|
| `validation_failed` | неверно заполнены поля | `invalid_fields` в ответе |
| `acceptance_missing` | не отмечена галочка privacy | поле `[acceptance]` |
| `spam` | сработал антиспам | honeypot, captcha, Akismet |
| `aborted` | отправку прервал код | хук `wpcf7_before_send_mail` |
| `mail_failed` | WordPress не смог отправить письмо | SMTP, вкладка Mail |
| `mail_sent` | WordPress отдал письмо | если не пришло: спам, To, SPF/DKIM |
| нет `feedback` / 4xx / 5xx | запрос не дошёл | JS, REST API, firewall |

## mail_failed

### Sender address rejected: not owned by user (553 5.7.1)

Реальный случай: moonflower.it

```
wordpress@site.it : MAIL FROM command failed
Sender address rejected: not owned by user web@site.it
SMTP 553, 5.7.1
```

Причина: форма отправляет от `wordpress@site.it`, а SMTP-вход выполнен как `web@site.it`.
Тестовое письмо FluentSMTP при этом проходит. В логе в From может стоять правильный `web@`:
смотреть на адрес в тексте ошибки.

Решение: форма → Mail → From (и в Mail (2), если включён):

```
Site name <web@site.it>
```

Или: в подключении FluentSMTP включить Force From Email и **выключить** Return Path
(включённый Return Path оставляет техническим отправителем From из формы).
Проверять новой отправкой с сайта, а не кнопкой Retry. Проверить остальные формы сайта.

### Другие ошибки SMTP

| Ошибка | Причина | Решение |
|---|---|---|
| `535 Authentication failed` | неверный логин / пароль | обновить пароль; для Gmail нужен App Password |
| `Could not connect to SMTP host` / timeout | хост, порт или блокировка хостингом | 465 + SSL или 587 + TLS, спросить хостинг |
| `certificate verify failed` | сертификат не совпадает с хостом | указать SMTP-хост из сертификата |
| `550 User unknown` | нет такого получателя | исправить To |
| `550 relay denied` | сервер не пересылает без авторизации | включить SMTP Authentication |
| `552` / message too large | большое вложение | уменьшить лимит файла |
| `451` / `421` / quota exceeded | лимит отправки | подождать, проверить лимиты |
| `Could not instantiate mail function` | нет SMTP, `mail()` отключён | настроить FluentSMTP |

### Настройки вкладки Mail

- **To**: корректный адрес, несколько через запятую.
- **From**: адрес на домене сайта, тот же, что в SMTP. Не `[your-email]`.
- **Additional headers**: `Reply-To: [your-email]`, имя тега как в форме.
- **File attachments**: только существующие теги `[file]`.
- Проверка ошибок конфигурации: Contact → Validate (`wvf`).

## spam

- **Honeypot**: скрытое поле заполнено автозаполнением браузера или скриптом.
- **Turnstile / reCAPTCHA**: неверные ключи, домен не добавлен, низкий score, токен истёк.
- **Скрипт captcha заблокирован**: cookie-баннер (iubenda и т.п.), JS-оптимизация, adblock.
- **Akismet**: тестовые данные похожи на спам.
- **Запрещённые слова**: Settings → Discussion → Disallowed Comment Keys.
- Причину показывает плагин Flamingo: вкладка Spam → Spam log.

## validation_failed / acceptance_missing

- Обязательное поле (`*`) скрыто через CSS и поэтому пустое.
- Неверный формат email / tel / number / date.
- Файл слишком большой или запрещённый тип (`limit`, `filetypes`, а также `upload_max_filesize` в PHP).
- Своя проверка в `wpcf7_validate_*`.

## Запрос не уходит или возвращает ошибку

- **Страница перезагружается, нет `feedback`**: не загружен JS Contact Form 7 или ошибка в Console. Частая причина: объединение / отложенная загрузка JS в кэш-плагине.
- **Кнопка неактивна**: не отмечена галочка `[acceptance]`.
- **Форма в popup / загружена через AJAX**: после вставки вызвать `wpcf7.init(form)`.
- **401 / 403**: REST API закрыт плагином безопасности, блокирует Cloudflare / ModSecurity, устаревший nonce в кэше.
- **404**: не работают permalinks → Settings → Permalinks → Save; или форма удалена.
- **500**: ошибка PHP → `WP_DEBUG_LOG`, `wp-content/debug.log`.
- **Вечная загрузка**: ответ не JSON (PHP warning в ответе) или SMTP timeout.

## mail_sent, но письмо не пришло

- Папка «Спам».
- В To остался тестовый адрес (после `wfe` вернуть адрес клиента).
- Нет SPF / DKIM / DMARC у домена → проверить на mail-tester.com.
- Почта домена у другого провайдера (Google, Microsoft), а сервер доставляет письмо локально → Email Routing: Remote.
- В форме включён `demo_mode: on` или `skip_mail: on` (Additional Settings).
- Плагин или mu-plugin отключает либо перенаправляет письма.

## После проверки

- [ ] Вернуть адрес клиента в To
- [ ] Проверить Mail (2)
- [ ] Проверить все формы сайта
- [ ] Очистить кэш
