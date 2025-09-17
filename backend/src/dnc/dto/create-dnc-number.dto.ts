import { IsString, IsOptional } from 'class-validator';

export class CreateDncNumberDto {
  @IsString()
  phoneNumber: string;

  @IsOptional()
  @IsString()
  reason?: string;
}

