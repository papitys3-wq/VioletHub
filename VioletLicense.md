# Ключи VioletHub

1. Разверни проект Netlify с функцией `violet-key.mjs` и зависимостью `@netlify/blobs`.
2. Выполни `node generate-violet-key.mjs 30`. Допустимые сроки — 7, 30, 90 и 180 дней.
3. Добавь полученную запись по хешу в JSON-переменную `VIOLET_LICENSES` в Netlify. Сохрани в ней старые записи для выданных, но ещё не активированных ключей. Передавай пользователю значение `Key` отдельно.
4. В своём Roblox-плейсе помести `VioletLicense.server.lua` в `ServerScriptService`, включи HTTP Requests и задай строковый атрибут `LicenseEndpoint` с адресом `https://<site>.netlify.app/.netlify/functions/violet-key`. Установи `main.lua` как LocalScript в `StarterPlayerScripts`.

Первая успешная проверка фиксирует срок действия ключа. Следующие проверки возвращают тот же срок. Ключ можно ввести снова после перезапуска, пока срок действует. Один ключ доступен любому, кто его знает.

