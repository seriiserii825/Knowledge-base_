# contact form 7 hidden field

Есть два разных способа, их легко перепутать:

| | Где пишется | Имя |
|---|---|---|
| Специальный тег `[_post_title]` | только вкладка **Mail** | с `_` в начале, готовый список |
| Своё поле `[hidden course-name]` | вкладка **Form** + **Mail** | любое, но **без** `_` в начале |

## 1. Специальные теги с `_` (поле в форме не нужно)

Пишутся сразу во вкладке Mail: Subject или Message body.

```
Subject: [_site_title] — Richiesta da [your-name]: [_post_title]

Pagina: [_post_title]
Link: [_post_url]
```

| Тег | Что выводит |
|---|---|
| `[_post_title]` | заголовок страницы/записи с формой |
| `[_post_url]` | ссылка на неё |
| `[_post_id]`, `[_post_name]` | ID, slug |
| `[_post_author]`, `[_post_author_email]` | автор |
| `[_url]` | адрес страницы, с которой отправили |
| `[_date]`, `[_time]` | дата и время отправки |
| `[_remote_ip]`, `[_user_agent]` | IP, браузер |
| `[_contact_form_title]` | название формы |
| `[_site_title]`, `[_site_url]`, `[_site_admin_email]` | данные сайта |

**Если `[_post_title]` приходит пустым:** теги `[_post_...]` работают, только когда
форма выведена внутри цикла WordPress и запись публичная, без пароля. В шаблоне:

```php
<?php while (have_posts()) : the_post(); ?>
  <?php echo do_shortcode('[contact-form-7 id="xxxxxxx"]'); ?>
<?php endwhile; ?>
```

`[_url]` работает и вне цикла.

## 2. Своё скрытое поле

Нужно, когда значение — не заголовок страницы. Например, на странице несколько
курсов в попапах, и в письме нужен конкретный курс.

Form:
```
[hidden course-name]
```

Mail:
```
Corso: [course-name]
```

**Не начинать имя с `_`:** CF7 выбрасывает из отправленных данных все поля с `_`,
и в письмо значение не попадёт.

### Заполнить через JS

```js
form.querySelector('[name="course-name"]').value = title;
```

Если форма одна на несколько попапов, заполнять при каждом открытии, иначе останется
название предыдущего курса.

### Заполнить через шорткод

Form:
```
[hidden course-name default:shortcode_attr]
```

functions.php (без фильтра CF7 игнорирует свой атрибут):
```php
add_filter('shortcode_atts_wpcf7', function ($out, $pairs, $atts) {
  if (isset($atts['course-name'])) {
    $out['course-name'] = $atts['course-name'];
  }
  return $out;
}, 10, 3);
```

Шаблон:
```php
echo do_shortcode('[contact-form-7 id="xxxxxxx" course-name="' . esc_attr($title) . '"]');
```

### Другие значения по умолчанию

```
[hidden source "sito"]          фиксированное значение
[hidden course default:get]     из URL: ?course=pnl
```

## Документация

- https://contactform7.com/hidden-field/
- https://contactform7.com/special-mail-tags/
