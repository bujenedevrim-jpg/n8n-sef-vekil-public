FROM n8nio/n8n:1.82.3

USER root
RUN mkdir -p /app
COPY workflow.json /app/workflow.json
COPY db-init.js /app/db-init.js
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh && chown -R node:node /app

USER node
ENTRYPOINT ["/app/start.sh"]
