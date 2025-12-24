#!/bin/bash
# Trino password file 생성 스크립트
# admin 사용자 생성 (비밀번호: admin)

echo "admin:admin" | htpasswd -ciB /dev/stdout admin | grep admin > trino-config/password.db
echo "Password file created: trino-config/password.db"
echo "Username: admin"
echo "Password: admin"

