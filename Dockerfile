# =====================================================================
# ETAPA 1: Construção da Aplicação (Build com Gradle Wrapper)
# =====================================================================
FROM eclipse-temurin:17-jdk-alpine AS build

WORKDIR /app

# Copia o wrapper e os arquivos de configuração do Gradle
COPY gradlew .
COPY gradle gradle
COPY build.gradle settings.gradle ./
RUN chmod +x gradlew

# Copia o código-fonte do microsserviço
COPY src src

# Gera diretamente o JAR executável (sem rodar testes nem travar na árvore de dependências)
RUN ./gradlew bootJar -x test --no-daemon

# =====================================================================
# ETAPA 2: Imagem Final de Execução (Runtime Leve + DevSecOps Non-Root)
# =====================================================================
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Cria usuário sem privilégios de root para segurança do container
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copia o artefato gerado na Etapa 1
COPY --from=build /app/build/libs/*.jar app.jar
RUN chown appuser:appgroup app.jar

USER appuser

EXPOSE 8082

ENTRYPOINT ["java", "-jar", "app.jar"]
