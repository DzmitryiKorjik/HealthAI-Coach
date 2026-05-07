FROM python:3.11-slim AS backend

WORKDIR /app

COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY backend/app ./app
COPY backend/migrations ./migrations
COPY backend/alembic.ini ./
COPY backend/pytest.ini ./
COPY backend/start.sh ./
RUN chmod +x start.sh

CMD ["./start.sh"]


FROM node:20-alpine AS frontend-builder

ARG VITE_API_URL=
ARG VITE_AIRFLOW_UI_URL=http://localhost:8080

ENV VITE_API_URL=${VITE_API_URL}
ENV VITE_AIRFLOW_UI_URL=${VITE_AIRFLOW_UI_URL}

WORKDIR /app

COPY Frontend/package*.json ./
RUN npm ci

COPY Frontend/ ./
RUN npm run build


FROM nginx:1.27-alpine AS frontend

COPY --from=frontend-builder /app/dist /usr/share/nginx/html
COPY Frontend/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]


FROM apache/airflow:2.10.4-python3.11 AS airflow

USER airflow
COPY airflow/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
