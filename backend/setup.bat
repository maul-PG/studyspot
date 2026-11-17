@echo off
set "PATH=D:\prak mobile\StudySpot\node-bin\node-v20.18.0-win-x64;%PATH%"
cd /d "D:\prak mobile\StudySpot\backend"
echo [Setup] Node version:
node -v
echo [Setup] NPM version:
call npm -v
echo [Setup] Installing dependencies...
call npm install
echo [Setup] Generating Prisma client...
call npx prisma generate
echo [Setup] Syncing database schema to Supabase...
call npx prisma db push --accept-data-loss
echo [Setup] Seeding Supabase database...
call node prisma/seed.js
echo [Setup] Complete!
