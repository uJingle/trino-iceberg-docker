#!/bin/bash

export JAVA_HOME="$(jrunscript -e 'java.lang.System.out.println(java.lang.System.getProperty("java.home"));')"
export HADOOP_HOME=/opt/hadoop
export HIVE_HOME=/opt/metastore
export METASTORE_HADOOP_VERSION=3.2.0
export HADOOP_CLASSPATH=${HADOOP_HOME}/share/hadoop/tools/lib/aws-java-sdk-bundle-1.11.375.jar:${HADOOP_HOME}/share/hadoop/tools/lib/hadoop-aws-${METASTORE_HADOOP_VERSION}.jar


# metastore
# initSchema only needs to be run once - check if schema already exists
if ! ${HIVE_HOME}/bin/schematool -info -dbType postgres 2>/dev/null; then
    echo "Initializing metastore schema..."
    ${HIVE_HOME}/bin/schematool -initSchema -dbType postgres
else
    echo "Metastore schema already initialized, skipping initSchema"
fi
${HIVE_HOME}/bin/start-metastore