
#!/bin/bash

set -e

echo "======================================"
echo " Maven Multi-Module Migration"
echo "======================================"

ROOT=$(pwd)

# Verify project
if [ ! -f "$ROOT/pom.xml" ]; then
    echo "ERROR: pom.xml not found!"
    exit 1
fi

if [ -d "product-backend" ] || [ -d "product-frontend" ]; then
    echo "ERROR: Modules already exist. Migration cancelled."
    exit 1
fi

# Backup old pom.xml
cp pom.xml pom.xml.backup

# Create backend structure
mkdir -p product-backend/src/main/java/enis/tn/{model,dao,util}

# Create frontend structure
mkdir -p product-frontend/src/main/java/enis/tn/servlet
mkdir -p product-frontend/src/main/webapp/WEB-INF

# Move backend Java classes
for package in model dao util; do
    if [ -d "src/main/java/enis/tn/$package" ]; then
        cp -a "src/main/java/enis/tn/$package/." \
            "product-backend/src/main/java/enis/tn/$package/"
    fi
done

# Move Servlet
if [ -d "src/main/java/enis/tn/servlet" ]; then
    cp -a src/main/java/enis/tn/servlet/. \
        product-frontend/src/main/java/enis/tn/servlet/
fi

# Move JSP files
if [ -d "src/main/webapp" ]; then
    find src/main/webapp -maxdepth 1 -name "*.jsp" \
        -exec cp -t product-frontend/src/main/webapp/ {} +
fi

# Preserve web.xml if present
if [ -f "src/main/webapp/WEB-INF/web.xml" ]; then
    cp src/main/webapp/WEB-INF/web.xml \
       product-frontend/src/main/webapp/WEB-INF/
fi

# Preserve old resources in backend
if [ -d "src/main/resources" ]; then
    mkdir -p product-backend/src/main/resources
    cp -a src/main/resources/. product-backend/src/main/resources/
fi

# Backup old source directory
mv src src.backup

# ======================================
# PARENT POM
# ======================================

cat > pom.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>

<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         https://maven.apache.org/xsd/maven-4.0.0.xsd">

    <modelVersion>4.0.0</modelVersion>

    <groupId>enis.tn</groupId>
    <artifactId>product-management</artifactId>
    <version>1.0-SNAPSHOT</version>

    <packaging>pom</packaging>

    <modules>
        <module>product-backend</module>
        <module>product-frontend</module>
    </modules>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.14.1</version>
                <configuration>
                    <release>25</release>
                </configuration>
            </plugin>
        </plugins>
    </build>

</project>
EOF

# ======================================
# BACKEND POM
# ======================================

cat > product-backend/pom.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>

<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         https://maven.apache.org/xsd/maven-4.0.0.xsd">

    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>enis.tn</groupId>
        <artifactId>product-management</artifactId>
        <version>1.0-SNAPSHOT</version>
        <relativePath>../pom.xml</relativePath>
    </parent>

    <artifactId>product-backend</artifactId>
    <packaging>jar</packaging>

    <dependencies>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <version>2.3.232</version>
        </dependency>
    </dependencies>

</project>
EOF

# ======================================
# FRONTEND POM
# ======================================

cat > product-frontend/pom.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>

<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         https://maven.apache.org/xsd/maven-4.0.0.xsd">

    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>enis.tn</groupId>
        <artifactId>product-management</artifactId>
        <version>1.0-SNAPSHOT</version>
        <relativePath>../pom.xml</relativePath>
    </parent>

    <artifactId>product-frontend</artifactId>
    <packaging>war</packaging>

    <dependencies>

        <!-- Backend JAR -->
        <dependency>
            <groupId>enis.tn</groupId>
            <artifactId>product-backend</artifactId>
            <version>${project.version}</version>
        </dependency>

        <!-- Servlet API -->
        <dependency>
            <groupId>jakarta.servlet</groupId>
            <artifactId>jakarta.servlet-api</artifactId>
            <version>6.1.0</version>
            <scope>provided</scope>
        </dependency>

        <!-- JSP API -->
        <dependency>
            <groupId>jakarta.servlet.jsp</groupId>
            <artifactId>jakarta.servlet.jsp-api</artifactId>
            <version>4.0.0</version>
            <scope>provided</scope>
        </dependency>

    </dependencies>

    <build>
        <finalName>product-frontend</finalName>

        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-war-plugin</artifactId>
                <version>3.4.0</version>
            </plugin>
        </plugins>
    </build>

</project>
EOF

echo ""
echo "======================================"
echo " Migration completed!"
echo "======================================"

echo ""
echo "New project structure:"
tree -L 5 -I 'target'

echo ""
echo "Building Maven modules..."

mvn clean package

echo ""
echo "======================================"
echo " BUILD COMPLETED"
echo "======================================"

echo "Backend JAR:"
ls -lh product-backend/target/*.jar

echo ""
echo "Frontend WAR:"
ls -lh product-frontend/target/*.war

echo ""
echo "Backend JAR inside WAR:"
jar tf product-frontend/target/product-frontend.war \
    | grep 'WEB-INF/lib/'

echo ""
echo "Done!"
