FROM eclipse-temurin:21-jdk AS build
WORKDIR /build

COPY .mvn/ .mvn
COPY mvnw pom.xml ./
RUN sed -i 's/\r$//' mvnw && chmod +x mvnw

# A lib precisa estar no Maven do container antes de compilar a loja
COPY lib/ lib/
RUN ./mvnw install:install-file \
    -Dfile=lib/lib-0.0.2-SNAPSHOT.jar \
    -DgroupId=com.critical-hit \
    -DartifactId=lib \
    -Dversion=0.0.2-SNAPSHOT \
    -Dpackaging=jar

COPY src/ src/
RUN ./mvnw clean package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app

COPY --from=build /build/target/loja-0.0.2-SNAPSHOT.war app.war

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.war"]
