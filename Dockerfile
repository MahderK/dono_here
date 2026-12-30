# Production deployment for the bundled pure-Dart matching REST service.
# No pub dependencies are required: matching_server.dart imports only dart:*
# and tools/matching_service.dart.
FROM dart:3.13
WORKDIR /app
COPY tools/ tools/
ENV PORT=8080
EXPOSE 8080
CMD ["dart", "tools/matching_server.dart"]
