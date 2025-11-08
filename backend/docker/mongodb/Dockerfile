FROM mongo:7.0

# Set environment variables
ENV MONGO_INITDB_ROOT_USERNAME=admin
ENV MONGO_INITDB_ROOT_PASSWORD=admin_password
ENV MONGO_INITDB_DATABASE=userdb

# Create app user and set permissions
COPY init-mongo.js /docker-entrypoint-initdb.d/

EXPOSE 27017
