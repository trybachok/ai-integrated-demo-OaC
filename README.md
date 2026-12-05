# Sentiment API

Приложение на Java и Spring Boot определяет тональность текста. Оно передает текст модели Qwen через Ollama и возвращает JSON со значением `positive`, `negative` или `neutral`.

## Локальный запуск

Нужны JDK 17 или новее и запущенный Docker с Docker Compose.

1. Из корня проекта запустите Ollama и скачайте модель:

   ```bash
   docker compose up -d ollama
   docker compose exec ollama ollama pull qwen2.5:0.5b
   ```

2. Узнайте порт Ollama, который Docker назначил на компьютере, и запустите приложение:

   ```bash
   ollama_port=$(docker compose port ollama 11434 | awk -F: 'END {print $NF}')
   SPRING_AI_OLLAMA_BASE_URL="http://127.0.0.1:${ollama_port}" \
     ./mvnw spring-boot:run -Dspring-boot.run.arguments=--spring.docker.compose.enabled=false
   ```

3. В другом терминале отправьте запрос:

   ```bash
   curl -fsSG http://localhost:8080/api/sentiment \
     --data-urlencode 'text=I love this product!'
   ```

   Ожидаемый ответ: `{"sentiment":"positive"}`.


## Конфигурация развертывания

- `Dockerfile` собирает образ приложения с Java 17.
- `k8s/ollama.yaml` запускает Ollama по внутреннему адресу `http://ollama:11434` и выделяет том на 2 ГиБ. После запуска нужно загрузить модель `qwen2.5:0.5b`.
- `k8s/app.yaml` запускает три реплики приложения. LoadBalancer дает доступ на порту 18080. Ingress через Traefik передает запросы к `/api` в приложение. HPA меняет число реплик от 3 до 6 по загрузке процессора. Для этого нужен Metrics Server.
- `k8s/servicemonitor.yaml` настраивает сбор метрик с `/actuator/prometheus` каждые 15 секунд. Prometheus собирает данные, Grafana показывает их на графиках.
