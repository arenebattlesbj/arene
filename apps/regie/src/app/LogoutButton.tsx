"use client";

export default function LogoutButton() {
  async function logout() {
    await fetch("/api/auth/deconnexion", { method: "POST" });
    window.location.assign("/connexion");
  }
  return <button onClick={() => void logout()} type="button">Se déconnecter</button>;
}
