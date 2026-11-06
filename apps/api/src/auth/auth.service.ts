import * as argon2 from "argon2";
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import { createHmac, randomBytes, randomInt, randomUUID } from "node:crypto";
import { SignJWT, jwtVerify } from "jose";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { isUniqueViolation, type DatabaseTransaction } from "../db/database.ts";
import {
  isDisposableEmail,
  isValidDeviceKey,
  isValidEmail,
  isValidPassword,
  isValidPhone,
  isValidPseudo,
  normalizeEmail,
  normalizePhone,
} from "./auth.ts";
import {
  AuthRepository,
  DeviceAccountLimitError,
  RegistrationConflictError,
  type AuthRole,
  type IdentityProvider,
  type AuthUser,
  type EmailCodePurpose,
} from "./auth.repository.ts";
import { IDENTITY_VERIFIER, type IdentityVerifier, type VerifiedIdentity } from "./identity-verifier.ts";
import { MAILER, type Mailer } from "./mailer.ts";
import { RATE_LIMIT_STORE, rateLimitExceeded, type RateLimitStore } from "../rate-limit.ts";

const ACCESS_TOKEN_SECONDS = 15 * 60;
const REFRESH_TOKEN_MS = 30 * 24 * 60 * 60 * 1000;
const LOGIN_LOCK_MS = 15 * 60 * 1000;
const LOGIN_FAILURE_LIMIT = 5;

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export interface AuthenticatedIdentity {
  userId: string;
  deviceId: string;
  accountCreatedAt: Date;
  accountVerified: boolean;
  roles: AuthRole[];
}

interface LoginFailures {
  count: number;
  lockedUntil: number;
  updatedAt: number;
}

@Injectable()
export class AuthService implements OnModuleInit, OnModuleDestroy {
  private readonly repository: AuthRepository;
  private readonly config: AppConfig;
  private readonly clock: Clock;
  private readonly mailer: Mailer;
  private readonly identityVerifier: IdentityVerifier;
  private readonly rateLimitStore: RateLimitStore;
  private readonly loginFailures = new Map<string, LoginFailures>();
  private readonly dummyPasswordHash: Promise<string>;
  private deletionTimer: NodeJS.Timeout | undefined;

  constructor(
    repository: AuthRepository,
    @Inject(CONFIG) config: AppConfig,
    @Inject(CLOCK) clock: Clock,
    @Inject(MAILER) mailer: Mailer,
    @Inject(IDENTITY_VERIFIER) identityVerifier: IdentityVerifier,
    @Inject(RATE_LIMIT_STORE) rateLimitStore: RateLimitStore,
  ) {
    this.repository = repository;
    this.config = config;
    this.clock = clock;
    this.mailer = mailer;
    this.identityVerifier = identityVerifier;
    this.rateLimitStore = rateLimitStore;
    this.dummyPasswordHash = argon2.hash(randomBytes(32).toString("hex"), { type: argon2.argon2id });
  }

  onModuleInit(): void {
    this.deletionTimer = setInterval(() => {
      void this.repository.finalizeExpiredDeletions(this.clock.now()).catch((error: unknown) => {
        console.error("Finalisation des suppressions différées impossible.", error);
      });
      void this.repository.expireModerationSuspensions(this.clock.now()).catch((error: unknown) => {
        console.error("Expiration des suspensions de modération impossible.", error);
      });
    }, 60_000);
    this.deletionTimer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.deletionTimer);
  }

  async register(input: {
    email: string;
    password: string;
    pseudo: string;
    phone?: string;
    deviceKey: string;
  }): Promise<void> {
    this.jwtKey();
    const email = normalizeEmail(input.email);
    if (!isValidEmail(email)) throw new BadRequestException("L'adresse e-mail n'est pas valide.");
    if (isDisposableEmail(email)) throw new BadRequestException("Les adresses e-mail jetables ne sont pas acceptées.");
    if (!isValidPassword(input.password)) throw new BadRequestException("Le mot de passe doit contenir au moins 8 caractères.");
    if (!isValidPseudo(input.pseudo)) {
      throw new BadRequestException("Le pseudo doit contenir 3 à 24 lettres, chiffres, points ou tirets bas.");
    }
    if (!isValidDeviceKey(input.deviceKey)) throw new BadRequestException("La clé de l'appareil n'est pas valide.");
    const phone = input.phone === undefined ? null : normalizePhone(input.phone);
    if (phone !== null && !isValidPhone(phone)) {
      throw new BadRequestException("Le numéro de téléphone n'est pas valide.");
    }

    const existingUser = await this.repository.findUserByEmail(email);
    if (existingUser && (existingUser.emailVerifiedAt || existingUser.status !== "active")) {
      throw this.registrationConflict("email");
    }

    if (!(await this.allowVerificationCode(email))) {
      throw rateLimitExceeded("Trop de codes demandés pour cette adresse. Réessaie dans un instant.");
    }
    const code = this.newCode();
    try {
      await this.repository.createEmailAccount({
        email,
        passwordHash: await argon2.hash(input.password, { type: argon2.argon2id }),
        pseudo: input.pseudo,
        phone,
        deviceKey: input.deviceKey,
        codeHash: this.hash(code),
      });
    } catch (error) {
      if (error instanceof DeviceAccountLimitError) {
        throw new ConflictException("La limite de trois comptes créés sur cet appareil en 30 jours est atteinte.");
      }
      if (error instanceof RegistrationConflictError) {
        throw this.registrationConflict(error.field);
      }
      if (isUniqueViolation(error)) throw new ConflictException("Cet e-mail, ce pseudo ou ce téléphone est déjà utilisé.");
      throw error;
    }
    await this.mailer.sendCode(email, code, "verification");
  }

  async resendVerificationCode(emailInput: string): Promise<void> {
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email) || !(await this.allowVerificationCode(email))) return;
    const code = this.newCode();
    if (!(await this.repository.createPendingVerificationCode(email, this.hash(code)))) return;
    await this.mailer.sendCode(email, code, "verification");
  }

  async verifyEmail(emailInput: string, code: string, deviceKey?: string, platform = "unknown"): Promise<AuthTokens> {
    this.jwtKey();
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email)) throw new BadRequestException("La demande de vérification n'est pas valide.");
    const user = await this.repository.consumeEmailCode(email, "verification", this.hash(code), undefined, this.clock.now());
    if (!user) throw new UnauthorizedException("Code invalide, expiré ou nombre d'essais dépassé.");
    if (user.status !== "active" || !user.emailVerifiedAt) throw new UnauthorizedException("Ce compte ne peut pas être utilisé.");
    const registeredDeviceKey = deviceKey ?? (await this.repository.firstDeviceKey(user.id));
    if (!registeredDeviceKey) throw new UnauthorizedException("Aucun appareil n'est associé à ce compte.");
    return this.createSession(user, registeredDeviceKey, platform);
  }

  async login(
    identifierInput: string,
    password: string,
    deviceKey: string,
    platform: string,
    address: string,
    deviceName = platform,
  ): Promise<AuthTokens | LoginChallenge> {
    this.jwtKey();
    const identifier = identifierInput.includes("@")
      ? normalizeEmail(identifierInput)
      : normalizePhone(identifierInput);
    if (!identifier || password.length > 128 || !isValidDeviceKey(deviceKey)) {
      throw new UnauthorizedException("Identifiants ou mot de passe incorrects.");
    }
    const attemptKey = `${address}:${identifier}`;
    const now = this.clock.now().getTime();
    for (const [key, failure] of this.loginFailures) {
      if (now - failure.updatedAt >= LOGIN_LOCK_MS) this.loginFailures.delete(key);
    }
    const attempts = this.loginFailures.get(attemptKey);
    if (attempts && attempts.lockedUntil > now) {
      throw new UnauthorizedException("Trop de tentatives. Réessayez dans 15 minutes.");
    }

    const user = await this.repository.findUserByIdentifier(identifier);
    const passwordHash = user?.passwordHash || (await this.dummyPasswordHash);
    const passwordMatches = await argon2.verify(passwordHash, password);
    if (!user || !passwordMatches || user.status !== "active") {
      const failures =
        attempts && attempts.lockedUntil > 0 && attempts.lockedUntil <= now
          ? { count: 0, lockedUntil: 0, updatedAt: now }
          : attempts ?? { count: 0, lockedUntil: 0, updatedAt: now };
      failures.count += 1;
      failures.updatedAt = now;
      if (failures.count >= LOGIN_FAILURE_LIMIT) failures.lockedUntil = now + LOGIN_LOCK_MS;
      this.loginFailures.set(attemptKey, failures);
      throw new UnauthorizedException(
        failures.lockedUntil > now
          ? "Trop de tentatives. Réessayez dans 15 minutes."
          : "Identifiants ou mot de passe incorrects.",
      );
    }

    if (!user.emailVerifiedAt) {
      this.loginFailures.delete(attemptKey);
      const email = user.email;
      if (await this.allowVerificationCode(email)) {
        const code = this.newCode();
        if (await this.repository.createPendingVerificationCode(email, this.hash(code))) {
          await this.mailer.sendCode(email, code, "verification");
        }
      }
      throw new ForbiddenException({ code: "EMAIL_NOT_VERIFIED", email });
    }

    this.loginFailures.delete(attemptKey);
    const knownDevice = await this.repository.hasKnownDevice(user.id, deviceKey);
    if (this.requiresTwoFactor(user) && !knownDevice) {
      return this.sendLoginChallenge(user, deviceKey, platform, deviceName);
    }
    return this.createSession(user, deviceKey, platform, deviceName, !knownDevice);
  }

  async verifyLoginChallenge(challengeId: string, code: string): Promise<AuthTokens> {
    if (!/^[\da-f-]{36}$/iu.test(challengeId) || !/^\d{6}$/u.test(code)) {
      throw new UnauthorizedException("Code de connexion invalide ou expiré.");
    }
    const challenge = await this.repository.consumeLoginChallenge(challengeId, this.hash(code), this.clock.now());
    if (!challenge) throw new UnauthorizedException("Code de connexion invalide ou expiré.");
    return this.createSession(challenge.user, challenge.deviceKey, challenge.platform, challenge.deviceName, true);
  }

  async loginWithGoogle(
    identityToken: string,
    deviceKey: string,
    platform = "unknown",
    deviceName = platform,
  ): Promise<AuthTokens | LoginChallenge> {
    return this.loginWithIdentity(await this.identityVerifier.verifyGoogle(identityToken), deviceKey, platform, deviceName);
  }

  async loginWithFacebook(
    accessToken: string,
    deviceKey: string,
    platform = "unknown",
    deviceName = platform,
  ): Promise<AuthTokens | LoginChallenge> {
    return this.loginWithIdentity(await this.identityVerifier.verifyFacebook(accessToken), deviceKey, platform, deviceName);
  }

  async rotate(refreshToken: string, deviceKey: string): Promise<AuthTokens> {
    if (!refreshToken || !isValidDeviceKey(deviceKey)) throw new UnauthorizedException("Jeton de renouvellement invalide.");
    const nextRefreshToken = this.newRefreshToken();
    const user = await this.repository.rotateRefreshToken({
      tokenHash: this.hash(refreshToken),
      deviceKey,
      nextTokenHash: this.hash(nextRefreshToken),
      nextExpiresAt: new Date(this.clock.now().getTime() + REFRESH_TOKEN_MS),
      now: this.clock.now(),
    });
    if (!user || !user.emailVerifiedAt || user.status !== "active") {
      throw new UnauthorizedException("Jeton de renouvellement invalide, expiré ou révoqué.");
    }
    const deviceVersion = await this.repository.deviceVersion(user.id, deviceKey);
    if (deviceVersion === null) throw new UnauthorizedException("Appareil révoqué.");
    return {
      accessToken: await this.accessToken(user, deviceKey, deviceVersion),
      refreshToken: nextRefreshToken,
      expiresIn: ACCESS_TOKEN_SECONDS,
    };
  }

  async logout(refreshToken: string): Promise<void> {
    if (!refreshToken) return;
    await this.repository.revokeRefreshToken(this.hash(refreshToken));
  }

  async requestPasswordReset(emailInput: string): Promise<void> {
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email)) return;
    const user = await this.repository.findUserByEmail(email);
    if (!user || user.status !== "active" || !user.emailVerifiedAt || !user.passwordHash) return;
    const code = this.newCode();
    await this.repository.createEmailCode(user.id, "password_reset", this.hash(code));
    try {
      await this.mailer.sendCode(email, code, "password_reset");
    } catch (error) {
      if (!(error instanceof ServiceUnavailableException)) throw error;
      console.error("Échec d’envoi du code de récupération par e-mail.");
    }
  }

  async resetPassword(emailInput: string, code: string, newPassword: string): Promise<void> {
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email) || !isValidPassword(newPassword)) {
      throw new BadRequestException("L'adresse e-mail ou le nouveau mot de passe n'est pas valide.");
    }
    const user = await this.repository.consumeEmailCode(
      email,
      "password_reset",
      this.hash(code),
      await argon2.hash(newPassword, { type: argon2.argon2id }),
      this.clock.now(),
    );
    if (!user) throw new UnauthorizedException("Code invalide, expiré ou nombre d'essais dépassé.");
  }

  async securityOverview(identity: AuthenticatedIdentity) {
    const user = await this.repository.userById(identity.userId);
    if (!user || user.status !== "active" || !user.emailVerifiedAt) {
      throw new UnauthorizedException("Ce compte ne peut pas être utilisé.");
    }
    return {
      email: user.email,
      emailVerified: true,
      phone: user.phone,
      hasPassword: Boolean(user.passwordHash),
      linkedProviders: await this.repository.linkedProviders(user.id),
      twoFactorEnabled: this.requiresTwoFactor(user),
      twoFactorRequired: user.roles.some((role) => ["createur_verifie", "regie", "admin"].includes(role)),
      devices: await this.repository.listDevices(user.id, identity.deviceId),
      alerts: await this.repository.securityAlerts(user.id),
      creatorVerification: await this.repository.creatorVerificationState(user.id),
    };
  }

  async requestSecurityConfirmationCode(identity: AuthenticatedIdentity): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    const code = this.newCode();
    await this.repository.createSecurityCode(user.id, "security_confirmation", this.hash(code));
    await this.mailer.sendCode(user.email, code, "security_confirmation");
    await this.audit(identity, "security_confirmation_requested");
  }

  async startEmailChange(
    identity: AuthenticatedIdentity,
    emailInput: string,
    password?: string,
    confirmationCode?: string,
  ): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email) || isDisposableEmail(email)) {
      throw new BadRequestException("Cette nouvelle adresse e-mail n'est pas valide.");
    }
    if (await this.repository.findUserByEmail(email)) throw new ConflictException("Cette adresse e-mail est déjà utilisée.");
    await this.reauthenticate(user, password, confirmationCode);
    const code = this.newCode();
    await this.repository.createEmailChangeCode(user.id, email, this.hash(code));
    await this.mailer.sendCode(email, code, "email_change");
    await this.audit(identity, "email_change_requested");
  }

  async confirmEmailChange(identity: AuthenticatedIdentity, code: string): Promise<void> {
    if (!/^\d{6}$/u.test(code)) throw new BadRequestException("Le code doit contenir six chiffres.");
    try {
      const email = await this.repository.consumeEmailChange(identity.userId, this.hash(code), this.clock.now());
      if (!email) throw new UnauthorizedException("Code invalide, expiré ou nombre d'essais dépassé.");
    } catch (error) {
      if (isUniqueViolation(error)) throw new ConflictException("Cette adresse e-mail est déjà utilisée.");
      throw error;
    }
    await this.audit(identity, "email_changed");
  }

  async updatePhone(identity: AuthenticatedIdentity, phone: string | null): Promise<void> {
    const normalizedPhone = phone === null ? null : normalizePhone(phone);
    if (normalizedPhone !== null && !isValidPhone(normalizedPhone)) {
      throw new BadRequestException("Le numéro de téléphone n'est pas valide.");
    }
    try {
      await this.repository.setPhone(identity.userId, normalizedPhone);
    } catch (error) {
      if (isUniqueViolation(error)) throw new ConflictException("Ce numéro de téléphone est déjà utilisé.");
      throw error;
    }
    await this.audit(identity, "phone_changed");
  }

  async changePassword(
    identity: AuthenticatedIdentity,
    newPassword: string,
    currentPassword?: string,
    confirmationCode?: string,
  ): Promise<void> {
    if (!isValidPassword(newPassword)) throw new BadRequestException("Le nouveau mot de passe doit contenir au moins 8 caractères.");
    const user = await this.requireActiveUser(identity.userId);
    await this.reauthenticate(user, currentPassword, confirmationCode);
    await this.repository.setPassword(user.id, await argon2.hash(newPassword, { type: argon2.argon2id }));
    await this.audit(identity, user.passwordHash ? "password_changed" : "password_created");
  }

  async linkIdentity(
    identity: AuthenticatedIdentity,
    provider: IdentityProvider,
    token: string,
    password?: string,
    confirmationCode?: string,
  ): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    await this.reauthenticate(user, password, confirmationCode);
    const verified = provider === "google"
      ? await this.identityVerifier.verifyGoogle(token)
      : await this.identityVerifier.verifyFacebook(token);
    if (!verified.emailVerified || verified.provider !== provider) {
      throw new UnauthorizedException("L'identité du fournisseur n'est pas vérifiée.");
    }
    try {
      const linked = await this.repository.linkIdentity(user.id, provider, verified.providerId);
      if (!linked) throw new ConflictException("Ce fournisseur est déjà lié à ce compte.");
    } catch (error) {
      if (isUniqueViolation(error)) throw new ConflictException("Ce compte fournisseur est déjà lié.");
      throw error;
    }
    await this.audit(identity, `${provider}_linked`);
  }

  async unlinkIdentity(
    identity: AuthenticatedIdentity,
    provider: IdentityProvider,
    password?: string,
    confirmationCode?: string,
  ): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    await this.reauthenticate(user, password, confirmationCode);
    if (!(await this.repository.unlinkIdentity(user.id, provider))) {
      throw new ConflictException("Garde au moins un moyen de te connecter à Arène.");
    }
    await this.audit(identity, `${provider}_unlinked`);
  }

  async setTwoFactor(
    identity: AuthenticatedIdentity,
    enabled: boolean,
    password?: string,
    confirmationCode?: string,
  ): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    await this.reauthenticate(user, password, confirmationCode);
    if (!(await this.repository.setTwoFactor(user.id, enabled))) {
      throw new ConflictException("La vérification en deux étapes est obligatoire pour ce rôle.");
    }
    await this.audit(identity, enabled ? "two_factor_enabled" : "two_factor_disabled");
  }

  async revokeDevice(identity: AuthenticatedIdentity, deviceId: string): Promise<void> {
    if (!/^[\da-f-]{36}$/iu.test(deviceId)) throw new BadRequestException("Appareil invalide.");
    if (!(await this.repository.revokeDevices(identity.userId, deviceId, identity.deviceId))) {
      throw new BadRequestException("Cet appareil est introuvable ou ne peut pas être déconnecté ici.");
    }

    await this.audit(identity, "device_disconnected");
  }

  async suspendAccountInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    suspendedUntil: Date,
  ): Promise<void> {
    if (
      !Number.isFinite(suspendedUntil.getTime()) ||
      !(await this.repository.suspendInTransaction(tx, userId, suspendedUntil))
    ) {
      throw new ConflictException("Ce compte est introuvable, inactif ou déjà suspendu.");
    }
  }

  async revokeOtherDevices(identity: AuthenticatedIdentity): Promise<void> {
    await this.repository.revokeDevices(identity.userId, null, identity.deviceId);
    await this.audit(identity, "other_devices_disconnected");
  }

  async reportUnknownDevice(identity: AuthenticatedIdentity, alertId: string): Promise<void> {
    if (!/^[\da-f-]{36}$/iu.test(alertId)) throw new BadRequestException("Alerte invalide.");
    const deviceKey = await this.repository.handleSecurityAlert(identity.userId, alertId);
    if (!deviceKey) throw new BadRequestException("Cette alerte a déjà été traitée ou n'existe pas.");
    const user = await this.requireActiveUser(identity.userId);
    await this.requestPasswordReset(user.email);
    await this.audit(identity, "unknown_device_reported");
  }

  async requestAccountDeletionCode(identity: AuthenticatedIdentity): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    const code = this.newCode();
    await this.repository.createSecurityCode(user.id, "account_delete", this.hash(code));
    await this.mailer.sendCode(user.email, code, "account_delete");
    await this.audit(identity, "account_deletion_code_requested");
  }

  async requestAccountDeletionCodeByEmail(emailInput: string): Promise<void> {
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email)) return;
    const user = await this.repository.findUserByEmail(email);
    if (!user || user.status !== "active" || !user.emailVerifiedAt) return;
    const code = this.newCode();
    await this.repository.createEmailCode(user.id, "account_delete", this.hash(code));
    try {
      await this.mailer.sendCode(user.email, code, "account_delete");
    } catch (error) {
      if (!(error instanceof ServiceUnavailableException)) throw error;
      console.error("Échec d’envoi du code de suppression par e-mail.");
    }
  }

  async deleteAccountByEmail(emailInput: string, confirmationCode: string): Promise<void> {
    const email = normalizeEmail(emailInput);
    if (!isValidEmail(email)) throw new UnauthorizedException("Code invalide ou expiré.");
    const user = await this.repository.consumeEmailCode(
      email,
      "account_delete",
      this.hash(confirmationCode),
      undefined,
      this.clock.now(),
    );
    if (!user || user.status !== "active" || !user.emailVerifiedAt) {
      throw new UnauthorizedException("Code invalide ou expiré.");
    }
    await this.repository.beginAccountDeletion(user.id);
  }

  async deleteAccount(
    identity: AuthenticatedIdentity,
    pseudo: string,
    password?: string,
    confirmationCode?: string,
  ): Promise<void> {
    const user = await this.requireActiveUser(identity.userId);
    if (pseudo !== user.pseudo) throw new BadRequestException("Le pseudo saisi ne correspond pas au compte.");
    if (password) await this.reauthenticate(user, password, undefined);
    else if (confirmationCode) {
      const valid = await this.repository.consumeSecurityCode(
        user.id,
        "account_delete",
        this.hash(confirmationCode),
        this.clock.now(),
      );
      if (!valid) throw new UnauthorizedException("Code de suppression invalide ou expiré.");
    } else {
      throw new UnauthorizedException("Confirme avec ton mot de passe ou le code envoyé par e-mail.");
    }
    await this.repository.beginAccountDeletion(user.id);
    await this.audit(identity, "account_deletion_scheduled");
  }

  async restoreAccount(emailInput: string, password: string, deviceKey: string, platform: string): Promise<AuthTokens | LoginChallenge> {
    const email = normalizeEmail(emailInput);
    const user = await this.repository.findUserByEmail(email);
    if (
      !user ||
      user.status !== "deletion_pending" ||
      !user.passwordHash ||
      !(await argon2.verify(user.passwordHash, password))
    ) {
      throw new UnauthorizedException("Impossible de restaurer ce compte avec ces identifiants.");
    }
    if (!(await this.repository.restoreAccount(user.id, this.clock.now()))) {
      throw new UnauthorizedException("Le délai de restauration est dépassé.");
    }
    await this.repository.recordSecurityAction(user.id, "account_restored", deviceKey);
    if (this.requiresTwoFactor(user)) return this.sendLoginChallenge(user, deviceKey, platform);
    return this.createSession(user, deviceKey, platform, platform, true);
  }

  async requestCreatorVerification(identity: AuthenticatedIdentity, input: {
    socialLinks: string[];
    followerCount: number;
    presentation: string;
  }) {
    if (input.socialLinks.length < 1 || input.socialLinks.length > 5 || input.socialLinks.some((link) => !isHttpUrl(link))) {
      throw new BadRequestException("Ajoute de 1 à 5 liens publics valides.");
    }
    if (!Number.isSafeInteger(input.followerCount) || input.followerCount < 0 || !input.presentation.trim()) {
      throw new BadRequestException("Complète les abonnés et la présentation.");
    }
    const request = await this.repository.requestCreatorVerification({
      userId: identity.userId,
      socialLinks: input.socialLinks,
      followerCount: input.followerCount,
      presentation: input.presentation.trim(),
    });
    await this.audit(identity, "creator_verification_requested");
    return request;
  }

  async decideCreatorVerification(
    admin: AuthenticatedIdentity,
    requestId: string,
    decision: "verified" | "refused",
    refusalReason?: string,
  ): Promise<void> {
    if (!/^[\da-f-]{36}$/iu.test(requestId)) throw new BadRequestException("Demande invalide.");
    if (decision === "refused" && !refusalReason?.trim()) {
      throw new BadRequestException("Indique la raison du refus.");
    }
    const userId = await this.repository.decideCreatorVerification(
      requestId,
      admin.userId,
      decision,
      decision === "refused" ? refusalReason!.trim() : null,
    );
    if (!userId) throw new BadRequestException("Cette demande a déjà été traitée ou n'existe pas.");
    await this.audit(admin, `creator_verification_${decision}`);
  }

  private async requireActiveUser(userId: string): Promise<AuthUser> {
    const user = await this.repository.userById(userId);
    if (!user || user.status !== "active" || !user.emailVerifiedAt) {
      throw new UnauthorizedException("Ce compte ne peut pas être utilisé.");
    }
    return user;
  }

  private async reauthenticate(user: AuthUser, password?: string, code?: string): Promise<void> {
    if (password && user.passwordHash && (await argon2.verify(user.passwordHash, password))) return;
    if (code && /^\d{6}$/u.test(code)) {
      const valid = await this.repository.consumeSecurityCode(
        user.id,
        "security_confirmation",
        this.hash(code),
        this.clock.now(),
      );
      if (valid) return;
    }
    throw new UnauthorizedException("Confirme avec ton mot de passe ou le code envoyé par e-mail.");
  }

  private audit(identity: AuthenticatedIdentity, action: string): Promise<void> {
    return this.repository.recordSecurityAction(identity.userId, action, identity.deviceId);
  }

  async me(identity: AuthenticatedIdentity): Promise<{
    id: string;
    email: string;
    emailVerifiedAt: Date;
    pseudo: string;
    phone: string | null;
    createdAt: Date;
    roles: AuthRole[];
  }> {
    const user = await this.repository.userById(identity.userId);
    if (!user || !user.emailVerifiedAt || user.status !== "active") {
      throw new UnauthorizedException("Ce compte ne peut pas être utilisé.");
    }
    return {
      id: user.id,
      email: user.email,
      emailVerifiedAt: user.emailVerifiedAt,
      pseudo: user.pseudo,
      phone: user.phone,
      createdAt: user.createdAt,
      roles: user.roles,
    };
  }

  async verifyAccessToken(token: string): Promise<AuthenticatedIdentity> {
    let payload;
    try {
      payload = (await jwtVerify(token, this.jwtKey())).payload;
    } catch (error) {
      if (error instanceof ServiceUnavailableException) throw error;
      throw new UnauthorizedException("Jeton d'accès invalide ou expiré.");
    }
    if (
      typeof payload.sub !== "string" ||
      typeof payload.deviceId !== "string" ||
      typeof payload.deviceVersion !== "number" ||
      !Number.isSafeInteger(payload.deviceVersion)
    ) {
      throw new UnauthorizedException("Jeton d'accès invalide.");
    }
    const user = await this.repository.userById(payload.sub);
    if (!user || !user.emailVerifiedAt || user.status !== "active") {
      throw new UnauthorizedException("Ce compte ne peut pas être utilisé.");
    }
    const deviceVersion = await this.repository.deviceVersion(user.id, payload.deviceId);
    if (deviceVersion === null || deviceVersion !== payload.deviceVersion) {
      throw new UnauthorizedException("Cette session a été révoquée.");
    }
    return {
      userId: user.id,
      deviceId: payload.deviceId,
      accountCreatedAt: user.createdAt,
      accountVerified: true,
      roles: user.roles,
    };
  }

  private async loginWithIdentity(
    identity: VerifiedIdentity,
    deviceKey: string,
    platform: string,
    deviceName: string,
  ): Promise<AuthTokens | LoginChallenge> {
    this.jwtKey();
    const email = normalizeEmail(identity.email);
    if (!identity.emailVerified || !isValidEmail(email) || isDisposableEmail(email) || !isValidDeviceKey(deviceKey)) {
      throw new UnauthorizedException("L'identité du fournisseur n'est pas vérifiée.");
    }
    const basePseudo =
      identity.displayName
        .normalize("NFKD")
        .replace(/\p{M}/gu, "")
        .replace(/[^\p{L}\p{N}._]/gu, "")
        .slice(0, 15) || "membre";
    const pseudo = `${basePseudo}_${randomBytes(3).toString("hex")}`.slice(0, 24);
    try {
      const { user, knownDevice } = await this.repository.resolveIdentity({
        provider: identity.provider,
        providerId: identity.providerId,
        email,
        pseudo,
        deviceKey,
        platform,
      });
      if (this.requiresTwoFactor(user) && !knownDevice) {
        return this.sendLoginChallenge(user, deviceKey, platform, deviceName);
      }
      return this.createSession(user, deviceKey, platform, deviceName, !knownDevice);
    } catch (error) {
      if (error instanceof DeviceAccountLimitError) {
        throw new UnauthorizedException("La limite de trois comptes créés sur cet appareil en 30 jours est atteinte.");
      }
      if (isUniqueViolation(error)) throw new UnauthorizedException("Impossible de créer ce compte fournisseur.");
      throw error;
    }
  }

  private async createSession(
    user: AuthUser,
    deviceKey: string,
    platform: string,
    deviceName = platform,
    isNewDevice = false,
  ): Promise<AuthTokens> {
    if (this.config.jwtSecret.length < 32) {
      throw new ServiceUnavailableException("La clé JWT doit contenir au moins 32 caractères.");
    }
    const refreshToken = this.newRefreshToken();
    const familyId = randomBytes(16).toString("hex");
    const deviceVersion = await this.repository.storeRefreshToken({
      userId: user.id,
      deviceKey,
      platform,
      tokenHash: this.hash(refreshToken),
      familyId,
      expiresAt: new Date(this.clock.now().getTime() + REFRESH_TOKEN_MS),
      deviceName,
    });
    if (isNewDevice) await this.repository.recordNewDeviceAlert(user.id, deviceKey, deviceName);
    return {
      accessToken: await this.accessToken(user, deviceKey, deviceVersion),
      refreshToken,
      expiresIn: ACCESS_TOKEN_SECONDS,
    };
  }

  private async accessToken(user: AuthUser, deviceKey: string, deviceVersion: number): Promise<string> {
    return new SignJWT({
      deviceId: deviceKey,
      accountCreatedAt: user.createdAt.toISOString(),
      accountVerified: Boolean(user.emailVerifiedAt),
      roles: user.roles,
      deviceVersion,
    })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(user.id)
      .setIssuedAt(Math.floor(this.clock.now().getTime() / 1000))
      .setExpirationTime(Math.floor(this.clock.now().getTime() / 1000) + ACCESS_TOKEN_SECONDS)
      .sign(this.jwtKey());
  }

  private jwtKey(): Uint8Array {
    if (this.config.jwtSecret.length < 32) {
      throw new ServiceUnavailableException("La clé JWT doit contenir au moins 32 caractères.");
    }
    return new TextEncoder().encode(this.config.jwtSecret);
  }

  private newCode(): string {
    return randomInt(0, 1_000_000).toString().padStart(6, "0");
  }

  private async allowVerificationCode(email: string): Promise<boolean> {
    const key = this.hash(normalizeEmail(email));
    if (!(await this.rateLimitStore.consume(`rate:auth:verification:minute:${key}`, 1, 60_000))) {
      return false;
    }
    return this.rateLimitStore.consume(`rate:auth:verification:hour:${key}`, 5, 60 * 60_000);
  }

  private registrationConflict(field: RegistrationConflictError["field"]): ConflictException {
    const message = {
      email: "Cette adresse e-mail est déjà utilisée.",
      pseudo: "Ce pseudo est déjà pris.",
      phone: "Ce numéro est déjà utilisé.",
    }[field];
    return new ConflictException(message);
  }

  private newRefreshToken(): string {
    return randomBytes(48).toString("base64url");
  }

  private hash(value: string): string {
    return createHmac("sha256", this.jwtKey()).update(value).digest("hex");
  }

  private requiresTwoFactor(user: AuthUser): boolean {
    return user.twoFactorEnabled || user.roles.some((role) => ["createur_verifie", "regie", "admin"].includes(role));
  }

  private async sendLoginChallenge(user: AuthUser, deviceKey: string, platform: string, deviceName = platform): Promise<LoginChallenge> {
    const challengeId = randomUUID();
    const code = this.newCode();
    await this.repository.createLoginChallenge({
      userId: user.id,
      codeHash: this.hash(code),
      challengeId,
      deviceKey,
      platform,
      deviceName,
    });
    await this.mailer.sendCode(user.email, code, "login_2fa");
    const [name, domain] = user.email.split("@");
    const emailMasked = `${name!.slice(0, 1)}***@${domain!}`;
    return { requiresTwoFactor: true, challengeId, emailMasked };
  }
}

export interface LoginChallenge {
  requiresTwoFactor: true;
  challengeId: string;
  emailMasked: string;
}

function isHttpUrl(value: string): boolean {
  try {
    const url = new URL(value);
    return url.protocol === "https:" || url.protocol === "http:";
  } catch {
    return false;
  }
}
