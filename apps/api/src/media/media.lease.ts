export async function withProcessingLease<T>(
  renewLease: () => Promise<boolean>,
  work: () => Promise<T>,
): Promise<T> {
  let renewing = false;
  let leaseLost = false;
  let renewalError: unknown;
  const timer = setInterval(() => {
    if (renewing) return;
    renewing = true;
    void renewLease()
      .then((renewed) => {
        if (!renewed) leaseLost = true;
      })
      .catch((error: unknown) => {
        leaseLost = true;
        renewalError = error;
      })
      .finally(() => {
        renewing = false;
      });
  }, 30_000);

  try {
    const result = await work();
    if (leaseLost) {
      throw new Error("Le bail de traitement du média a été perdu.", { cause: renewalError });
    }
    return result;
  } finally {
    clearInterval(timer);
  }
}
