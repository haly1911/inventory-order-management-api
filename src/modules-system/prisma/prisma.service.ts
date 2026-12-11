import { Injectable, OnModuleInit } from '@nestjs/common';
import { PrismaClient } from './generated/prisma/client';
import { DATABASE_URL } from '../../common/constant/app.constant';
import { PrismaMariaDb } from '@prisma/adapter-mariadb';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit {
  constructor() {
    const url = new URL(DATABASE_URL as string);

    const adapter = new PrismaMariaDb({
      host: url.hostname,
      port: Number(url.port),
      user: decodeURIComponent(url.username),
      password: decodeURIComponent(url.password),
      database: url.pathname.slice(1),
      allowPublicKeyRetrieval: true,
      connectionLimit: 5,
    });

    super({ adapter, omit: { users: { password: true } } });
  }

  async onModuleInit() {
    try {
      await this.$queryRaw`SELECT 1 + 1 AS result`;
      console.log('✅ [PRISMA] Connection has been established successfully');
    } catch (error) {
      console.error('❌ [PRISMA] Unable to connect to the database: ', error);
    }
  }
}
