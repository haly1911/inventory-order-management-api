import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import cookieParser from 'cookie-parser';
import { PORT } from './common/constant/app.constant';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  app.use(cookieParser);
  app.setGlobalPrefix('api');

  await app.listen(PORT as string, () => {
    console.log(`Gateway is running on port: ${PORT}`);
  });
}
bootstrap();
