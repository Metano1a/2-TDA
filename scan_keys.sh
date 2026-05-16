#!/bin/bash
CURSOR=0
while true; do
    # Выполняем SCAN, результат содержит две строки: курсор и список ключей
    read -r CURSOR KEYS_OUT <<< $(redis-cli SCAN $CURSOR)
    
    # Если KEYS_OUT пустая, переходим к следующей итерации (но обычно есть ключи)
    for key in $KEYS_OUT; do
        type=$(redis-cli TYPE "$key")
        echo "Key: $key, Type: $type"
        case "$type" in
            string)
                redis-cli GET "$key"
                ;;
            hash)
                redis-cli HGETALL "$key"
                ;;
            list)
                redis-cli LRANGE "$key" 0 -1
                ;;
            set)
                redis-cli SMEMBERS "$key"
                ;;
            zset)
                redis-cli ZRANGE "$key" 0 -1 WITHSCORES
                ;;
        esac
        echo "---"
    done
    
    # Если курсор стал 0 — это конец итерации
    [ "$CURSOR" -eq 0 ] && break
done