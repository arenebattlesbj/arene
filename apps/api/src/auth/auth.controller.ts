import { Transform } from "class-transformer";
import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  Patch,
  Post,
  Req,
  UseGuards,
} from "@nestjs/common";
import {
  ApiProperty,
  ApiPropertyOptional,
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiExtraModels,
  getSchemaPath,
  ApiResponse,
  ApiTags,
} from "@nestjs/swagger";
import {
  IsEmail,
  IsArray,
  ArrayMaxSize,
  ArrayMinSize,
  IsBoolean,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
} from "class-validator";
import { AuthGuard, AuthRateLimitGuard, CurrentIdentity, Roles, RolesGuard } from "./auth.guards.ts";
import { AuthService, type AuthenticatedIdentity } from "./auth.service.ts";
import type { AuthDevice, AuthRole, IdentityProvider } from "./auth.repository.ts";
import { normalizePhone } from "./auth.ts";

class AuthTokensResponse {
  @ApiProperty() accessToken!: string;
  @ApiProperty() refreshToken!: string;
  @ApiProperty({ type: "integer", description: "Durée de validité du jeton d’accès, en secondes." }) expiresIn!: number;
}

class LoginChallengeResponse {
  @ApiProperty({ type: "boolean", enum: [true] }) requiresTwoFactor!: true;
  @ApiProperty({ format: "uuid" }) challengeId!: string;
  @ApiProperty() emailMasked!: string;
}

class MessageResponse {
  @ApiProperty() message!: string;
}

class MeResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ format: "email" }) email!: string;
  @ApiProperty({ format: "date-time" }) emailVerifiedAt!: Date;
  @ApiProperty() pseudo!: string;
  @ApiProperty({ type: "string", nullable: true }) phone!: string | null;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ type: "array", items: { type: "string", enum: ["membre", "createur_verifie", "regie", "admin"] } }) roles!: AuthRole[];
}

class SecurityDeviceResponse implements AuthDevice {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() name!: string;
  @ApiProperty() platform!: string;
  @ApiProperty({ format: "date-time" }) firstSeenAt!: Date;
  @ApiProperty({ format: "date-time" }) lastSeenAt!: Date;
  @ApiProperty() current!: boolean;
}

class SecurityAlertResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() deviceName!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

class CreatorVerificationStateResponse {
  @ApiProperty({ enum: ["pending", "verified", "refused", "none"] }) status!: "pending" | "verified" | "refused" | "none";
  @ApiProperty({ type: "string", nullable: true }) refusalReason!: string | null;
}

class CreatorVerificationRequestResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() status!: string;
}

class SecurityOverviewResponse {
  @ApiProperty({ format: "email" }) email!: string;
  @ApiProperty() emailVerified!: boolean;
  @ApiProperty({ type: "string", nullable: true }) phone!: string | null;
  @ApiProperty() hasPassword!: boolean;
  @ApiProperty({ type: "array", items: { type: "string", enum: ["google", "facebook"] } }) linkedProviders!: IdentityProvider[];
  @ApiProperty() twoFactorEnabled!: boolean;
  @ApiProperty() twoFactorRequired!: boolean;
  @ApiProperty({ type: [SecurityDeviceResponse] }) devices!: SecurityDeviceResponse[];
  @ApiProperty({ type: [SecurityAlertResponse] }) alerts!: SecurityAlertResponse[];
  @ApiProperty({ type: CreatorVerificationStateResponse }) creatorVerification!: CreatorVerificationStateResponse;
}

class RegisterDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
  @ApiProperty({ minLength: 8, maxLength: 128, writeOnly: true }) @IsString() @MinLength(8) @MaxLength(128) password!: string;
  @ApiProperty({ minLength: 3, maxLength: 24 }) @IsString() @Length(3, 24) pseudo!: string;
  @Transform(({ value }) => (typeof value === "string" ? normalizePhone(value) : value))
  @ApiPropertyOptional({ minLength: 7, maxLength: 16 }) @IsOptional() @IsString() @Length(7, 16) phone?: string;
  @ApiProperty({ minLength: 8, maxLength: 200 }) @IsString() @Length(8, 200) deviceKey!: string;
}

class VerificationDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
  @ApiProperty({ pattern: "^\\d{6}$" }) @IsString() @Matches(/^\d{6}$/u) code!: string;
}

class ResendVerificationDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
}

class LoginDto {
  @ApiProperty({ minLength: 1, maxLength: 254 }) @IsString() @Length(1, 254) identifier!: string;
  @ApiProperty({ minLength: 1, maxLength: 128, writeOnly: true }) @IsString() @MinLength(1) @MaxLength(128) password!: string;
  @ApiProperty({ minLength: 8, maxLength: 200 }) @IsString() @Length(8, 200) deviceKey!: string;
  @ApiPropertyOptional({ enum: ["android", "ios", "web"] }) @IsOptional() @IsString() @IsIn(["android", "ios", "web"]) platform?: string;
  @ApiPropertyOptional({ maxLength: 80 }) @IsOptional() @IsString() @MaxLength(80) deviceName?: string;
}

class LoginChallengeDto {
  @ApiProperty({ format: "uuid" }) @IsString() @Matches(/^[\da-f-]{36}$/iu) challengeId!: string;
  @ApiProperty({ pattern: "^\\d{6}$" }) @IsString() @Matches(/^\d{6}$/u) code!: string;
}

class SocialLoginDto {
  @ApiProperty({ minLength: 1, maxLength: 8192, writeOnly: true }) @IsString() @MinLength(1) @MaxLength(8192) token!: string;
  @ApiProperty({ minLength: 8, maxLength: 200 }) @IsString() @Length(8, 200) deviceKey!: string;
  @ApiPropertyOptional({ enum: ["android", "ios", "web"] }) @IsOptional() @IsString() @IsIn(["android", "ios", "web"]) platform?: string;
  @ApiPropertyOptional({ maxLength: 80 }) @IsOptional() @IsString() @MaxLength(80) deviceName?: string;
}

class RestoreAccountDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
  @ApiProperty({ minLength: 8, maxLength: 128, writeOnly: true }) @IsString() @MinLength(8) @MaxLength(128) password!: string;
  @ApiProperty({ minLength: 8, maxLength: 200 }) @IsString() @Length(8, 200) deviceKey!: string;
  @ApiPropertyOptional({ enum: ["android", "ios", "web"] }) @IsOptional() @IsString() @IsIn(["android", "ios", "web"]) platform?: string;
}

class ReauthenticationDto {
  @ApiPropertyOptional({ maxLength: 128, writeOnly: true }) @IsOptional() @IsString() @MaxLength(128) password?: string;
  @ApiPropertyOptional({ pattern: "^\\d{6}$" }) @IsOptional() @IsString() @Matches(/^\d{6}$/u) confirmationCode?: string;
}

class EmailChangeDto extends ReauthenticationDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
}

class CodeDto {
  @ApiProperty({ pattern: "^\\d{6}$" }) @IsString() @Matches(/^\d{6}$/u) code!: string;
}

class PhoneDto {
  @Transform(({ value }) => (typeof value === "string" ? normalizePhone(value) : value))
  @ApiPropertyOptional({ nullable: true, pattern: "^\\+[1-9]\\d{6,14}$" }) @IsOptional() @IsString() @Matches(/^\+[1-9]\d{6,14}$/u) phone?: string | null;
}

class PasswordChangeDto extends ReauthenticationDto {
  @ApiProperty({ minLength: 8, maxLength: 128, writeOnly: true }) @IsString() @MinLength(8) @MaxLength(128) newPassword!: string;
}

class TwoFactorDto extends ReauthenticationDto {
  @ApiProperty() @IsBoolean() enabled!: boolean;
}

class IdentityLinkDto extends ReauthenticationDto {
  @ApiProperty({ minLength: 1, maxLength: 8192, writeOnly: true }) @IsString() @MinLength(1) @MaxLength(8192) token!: string;
}

class CreatorVerificationDto {
  @ApiProperty({ type: [String], minItems: 1, maxItems: 5, maxLength: 300 }) @IsArray() @ArrayMinSize(1) @ArrayMaxSize(5) @IsString({ each: true }) @MaxLength(300, { each: true }) socialLinks!: string[];
  @ApiProperty({ minimum: 0, maximum: 100000000 }) @IsInt() @Min(0) @Max(100000000) followerCount!: number;
  @ApiProperty({ minLength: 1, maxLength: 500 }) @IsString() @Length(1, 500) presentation!: string;
}

class CreatorDecisionDto {
  @ApiProperty({ enum: ["verified", "refused"] }) @IsIn(["verified", "refused"]) decision!: "verified" | "refused";
  @ApiPropertyOptional({ maxLength: 500 }) @IsOptional() @IsString() @MaxLength(500) refusalReason?: string;
}

class DeleteAccountDto extends ReauthenticationDto {
  @ApiProperty({ minLength: 3, maxLength: 24 }) @IsString() @Length(3, 24) pseudo!: string;
}

class WebAccountDeletionDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 })
  @IsEmail()
  @MaxLength(254)
  email!: string;

  @ApiPropertyOptional({ pattern: "^\\d{6}$" })
  @IsOptional()
  @IsString()
  @Matches(/^\d{6}$/u)
  code?: string;
}

class RefreshDto {
  @ApiProperty({ minLength: 1, maxLength: 256, writeOnly: true }) @IsString() @MinLength(1) @MaxLength(256) refreshToken!: string;
  @ApiProperty({ minLength: 8, maxLength: 200 }) @IsString() @Length(8, 200) deviceKey!: string;
}

class LogoutDto {
  @ApiProperty({ minLength: 1, maxLength: 256, writeOnly: true }) @IsString() @MinLength(1) @MaxLength(256) refreshToken!: string;
}

class ForgotPasswordDto {
  @Transform(({ value }) => (typeof value === "string" ? value.trim().toLowerCase() : value))
  @ApiProperty({ format: "email", maxLength: 254 }) @IsEmail() @MaxLength(254) email!: string;
}

class ResetPasswordDto extends ForgotPasswordDto {
  @ApiProperty({ pattern: "^\\d{6}$" }) @IsString() @Matches(/^\d{6}$/u) code!: string;
  @ApiProperty({ minLength: 8, maxLength: 128, writeOnly: true }) @IsString() @MinLength(8) @MaxLength(128) newPassword!: string;
}

@Controller("auth")
@ApiTags("Authentification")
@ApiExtraModels(AuthTokensResponse, LoginChallengeResponse, MessageResponse)
@UseGuards(AuthRateLimitGuard)
export class AuthController {
  private readonly auth: AuthService;

  constructor(auth: AuthService) {
    this.auth = auth;
  }

  @Post("inscription")
  @HttpCode(202)
  @ApiResponse({ status: 202, description: "Demande acceptée ; le code est envoyé par e-mail.", type: MessageResponse })
  async register(@Body() body: RegisterDto): Promise<{ message: string }> {
    await this.auth.register(body);
    return { message: "Un code de vérification a été envoyé." };
  }

  @Post("verification")
  @ApiCreatedResponse({ description: "Adresse vérifiée ; jetons de session renvoyés.", type: AuthTokensResponse })
  async verify(@Body() body: VerificationDto) {
    return this.auth.verifyEmail(body.email, body.code);
  }

  @Post("verification/renvoyer")
  @HttpCode(202)
  @ApiResponse({ status: 202, description: "Demande acceptée sans révéler si l'adresse existe ou est vérifiée.", type: MessageResponse })
  async resendVerification(@Body() body: ResendVerificationDto): Promise<{ message: string }> {
    await this.auth.resendVerificationCode(body.email);
    return { message: "Si cette adresse correspond à un compte non vérifié, un code sera envoyé si le renvoi est disponible." };
  }

  @Post("connexion")
  @ApiCreatedResponse({ description: "Jetons de session ou défi de double vérification.", schema: { oneOf: [{ $ref: getSchemaPath(AuthTokensResponse) }, { $ref: getSchemaPath(LoginChallengeResponse) }] } })
  async login(
    @Body() body: LoginDto,
    @Req() request: { ip?: string; socket: { remoteAddress?: string } },
  ) {
    return this.auth.login(
      body.identifier,
      body.password,
      body.deviceKey,
      body.platform ?? "unknown",
      request.ip ?? request.socket.remoteAddress ?? "unknown",
      body.deviceName,
    );
  }

  @Post("google")
  @ApiCreatedResponse({ description: "Jetons de session ou défi de double vérification.", schema: { oneOf: [{ $ref: getSchemaPath(AuthTokensResponse) }, { $ref: getSchemaPath(LoginChallengeResponse) }] } })
  async google(@Body() body: SocialLoginDto) {
    return this.auth.loginWithGoogle(body.token, body.deviceKey, body.platform ?? "unknown", body.deviceName);
  }

  @Post("facebook")
  @ApiCreatedResponse({ description: "Jetons de session ou défi de double vérification.", schema: { oneOf: [{ $ref: getSchemaPath(AuthTokensResponse) }, { $ref: getSchemaPath(LoginChallengeResponse) }] } })
  async facebook(@Body() body: SocialLoginDto) {
    return this.auth.loginWithFacebook(body.token, body.deviceKey, body.platform ?? "unknown", body.deviceName);
  }

  @Post("connexion/verification")
  @ApiCreatedResponse({ description: "Défi confirmé ; jetons de session renvoyés.", type: AuthTokensResponse })
  async verifyLoginChallenge(@Body() body: LoginChallengeDto) {
    return this.auth.verifyLoginChallenge(body.challengeId, body.code);
  }

  @Post("restaurer")
  @ApiCreatedResponse({ description: "Compte restauré ; jetons de session renvoyés.", type: AuthTokensResponse })
  async restoreAccount(@Body() body: RestoreAccountDto) {
    return this.auth.restoreAccount(body.email, body.password, body.deviceKey, body.platform ?? "unknown");
  }

  @Post("renouveler")
  @ApiCreatedResponse({ description: "Jetons renouvelés.", type: AuthTokensResponse })
  async refresh(@Body() body: RefreshDto) {
    return this.auth.rotate(body.refreshToken, body.deviceKey);
  }

  @Post("deconnexion")
  @HttpCode(204)
  @ApiNoContentResponse({ description: "Session révoquée." })
  async logout(@Body() body: LogoutDto): Promise<void> {
    await this.auth.logout(body.refreshToken);
  }

  @Post("mot-de-passe-oublie")
  @HttpCode(202)
  @ApiResponse({ status: 202, description: "Demande acceptée sans révéler si le compte existe.", type: MessageResponse })
  async forgotPassword(@Body() body: ForgotPasswordDto): Promise<{ message: string }> {
    await this.auth.requestPasswordReset(body.email);
    return {
      message: "Si un compte éligible est associé à cette adresse, les instructions seront envoyées si le service e-mail est disponible.",
    };
  }

  @Post("nouveau-mot-de-passe")
  @HttpCode(204)
  @ApiNoContentResponse({ description: "Mot de passe modifié." })
  async resetPassword(@Body() body: ResetPasswordDto): Promise<void> {
    await this.auth.resetPassword(body.email, body.code, body.newPassword);
  }

  @Post("suppression-web/code")
  @HttpCode(202)
  async webDeletionCode(@Body() body: WebAccountDeletionDto) {
    await this.auth.requestAccountDeletionCodeByEmail(body.email);
    return { message: "Si un compte vérifié existe à cette adresse, un code sera envoyé." };
  }

  @Post("suppression-web/confirmation")
  @HttpCode(202)
  async confirmWebDeletion(@Body() body: WebAccountDeletionDto) {
    if (!body.code) throw new BadRequestException("Saisis le code reçu par e-mail.");
    await this.auth.deleteAccountByEmail(body.email, body.code);
    return { message: "La suppression est programmée. Tu as 30 jours pour changer d’avis." };
  }
}

@Controller("moi/securite")
@ApiTags("Sécurité du compte")
@ApiBearerAuth()
@ApiExtraModels(SecurityOverviewResponse, SecurityDeviceResponse, SecurityAlertResponse, CreatorVerificationStateResponse, CreatorVerificationRequestResponse)
@UseGuards(AuthGuard, AuthRateLimitGuard)
export class AccountSecurityController {
  private readonly auth: AuthService;

  constructor(auth: AuthService) {
    this.auth = auth;
  }

  @Get()
  @ApiOkResponse({ type: SecurityOverviewResponse })
  overview(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.auth.securityOverview(identity);
  }

  @Post("confirmation-code") @HttpCode(202)
  async confirmationCode(@CurrentIdentity() identity: AuthenticatedIdentity) {
    await this.auth.requestSecurityConfirmationCode(identity);
  }

  @Post("email/demander") @HttpCode(202)
  async startEmailChange(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: EmailChangeDto) {
    await this.auth.startEmailChange(identity, body.email, body.password, body.confirmationCode);
  }

  @Post("email/confirmer") @HttpCode(204)
  async confirmEmailChange(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: CodeDto) {
    await this.auth.confirmEmailChange(identity, body.code);
  }

  @Patch("telephone") @HttpCode(204)
  async updatePhone(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: PhoneDto) {
    await this.auth.updatePhone(identity, body.phone ?? null);
  }

  @Post("mot-de-passe") @HttpCode(204)
  async changePassword(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: PasswordChangeDto) {
    await this.auth.changePassword(identity, body.newPassword, body.password, body.confirmationCode);
  }

  @Post("comptes-lies/:provider") @HttpCode(204)
  async linkIdentity(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("provider") provider: string,
    @Body() body: IdentityLinkDto,
  ) {
    await this.auth.linkIdentity(identity, parseProvider(provider), body.token, body.password, body.confirmationCode);
  }

  @Delete("comptes-lies/:provider") @HttpCode(204)
  async unlinkIdentity(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("provider") provider: string,
    @Body() body: ReauthenticationDto,
  ) {
    await this.auth.unlinkIdentity(identity, parseProvider(provider), body.password, body.confirmationCode);
  }

  @Patch("deux-etapes") @HttpCode(204)
  async setTwoFactor(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: TwoFactorDto) {
    await this.auth.setTwoFactor(identity, body.enabled, body.password, body.confirmationCode);
  }

  @Get("appareils")
  @ApiOkResponse({ type: SecurityDeviceResponse, isArray: true })
  async devices(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return (await this.auth.securityOverview(identity)).devices;
  }

  @Delete("appareils/:id") @HttpCode(204)
  async revokeDevice(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id") id: string) {
    await this.auth.revokeDevice(identity, id);
  }

  @Delete("appareils") @HttpCode(204)
  async revokeOtherDevices(@CurrentIdentity() identity: AuthenticatedIdentity) {
    await this.auth.revokeOtherDevices(identity);
  }

  @Get("alertes")
  @ApiOkResponse({ type: SecurityAlertResponse, isArray: true })
  async alerts(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return (await this.auth.securityOverview(identity)).alerts;
  }

  @Post("alertes/:id/non-moi") @HttpCode(204)
  async reportUnknownDevice(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id") id: string) {
    await this.auth.reportUnknownDevice(identity, id);
  }

  @Post("verification-createur") @HttpCode(201)
  @ApiCreatedResponse({ type: CreatorVerificationRequestResponse })
  async requestCreatorVerification(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreatorVerificationDto,
  ) {
    return this.auth.requestCreatorVerification(identity, body);
  }

  @Get("verification-createur")
  @ApiOkResponse({ type: CreatorVerificationStateResponse })
  async creatorVerificationState(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return (await this.auth.securityOverview(identity)).creatorVerification;
  }

  @Post("suppression/code") @HttpCode(202)
  async deletionCode(@CurrentIdentity() identity: AuthenticatedIdentity) {
    await this.auth.requestAccountDeletionCode(identity);
  }

  @Delete("compte") @HttpCode(204)
  async deleteAccount(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: DeleteAccountDto) {
    await this.auth.deleteAccount(identity, body.pseudo, body.password, body.confirmationCode);
  }
}

@Controller("admin/createurs/verifications")
@ApiTags("Administration")
@ApiBearerAuth()
@UseGuards(AuthGuard, RolesGuard)
@Roles("admin")
export class CreatorVerificationAdminController {
  private readonly auth: AuthService;

  constructor(auth: AuthService) {
    this.auth = auth;
  }

  @Post(":id/decision") @HttpCode(204)
  async decide(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id") id: string,
    @Body() body: CreatorDecisionDto,
  ) {
    await this.auth.decideCreatorVerification(identity, id, body.decision, body.refusalReason);
  }
}

@Controller("moi")
@ApiTags("Compte")
@ApiBearerAuth()
@ApiExtraModels(MeResponse)
@UseGuards(AuthGuard)
export class MeController {
  private readonly auth: AuthService;

  constructor(auth: AuthService) {
    this.auth = auth;
  }

  @Get()
  @ApiOkResponse({ type: MeResponse })
  async me(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.auth.me(identity);
  }
}

function parseProvider(provider: string): IdentityProvider {
  if (provider === "google" || provider === "facebook") return provider;
  throw new BadRequestException("Fournisseur inconnu.");
}
