/// RSA mit kleinen Zahlen, wie es Rätsel benutzen (ARC-027).
///
/// N = p · q, φ = (p − 1) · (q − 1); e und d sind Kehrwerte voneinander
/// modulo φ. Verschlüsselt wird mit m^e mod N, entschlüsselt mit c^d mod N.
library;

import '../../src/result.dart';
import '../primes/primes.dart';

typedef RsaPrimes = ({BigInt p, BigInt q});

extension RsaValues on RsaPrimes {
  BigInt get n => p * q;
  BigInt get phi => (p - BigInt.one) * (q - BigInt.one);

  /// Der andere Schlüssel zu [key]; `null`, wenn [key] und φ einen gemeinsamen
  /// Teiler haben und darum kein Schlüsselpaar existiert.
  BigInt? otherKey(BigInt key) {
    if (key.gcd(phi) != BigInt.one) return null;
    return phi == BigInt.one ? BigInt.one : key.modInverse(phi);
  }
}

/// Eine Zahl aus Ziffern im Feld [field].
Result<BigInt> rsaNumber(String text, String field) {
  final digits = text.replaceAll(RegExp(r'\s'), '');
  return RegExp(r'^[0-9]+$').hasMatch(digits)
      ? Ok(BigInt.parse(digits))
      : Err(AppException('error_rsa_number', fields: {'field': field}));
}

/// Liest p und q und prüft sie: zwei verschiedene Primzahlen.
Result<RsaPrimes> rsaPrimes(String p, String q) => _prime(p, 'prime_p').flatMap(
  (p) => _prime(q, 'prime_q').flatMap(
    (q) => p == q
        ? const Err(
            AppException('error_rsa_same', fields: {'field': 'prime_q'}),
          )
        : Ok((p: p, q: q)),
  ),
);

Result<BigInt> _prime(String text, String field) =>
    rsaNumber(text, field).flatMap(
      (value) => isPrime(value)
          ? Ok(value)
          : Err(AppException('error_rsa_not_prime', fields: {'field': field})),
    );

/// Liest den Schlüssel im Feld [field] und liefert ihn mit seinem Gegenstück.
Result<({BigInt key, BigInt other})> rsaKey(
  String text,
  String field,
  RsaPrimes primes,
) => rsaNumber(text, field).flatMap((key) {
  final other = primes.otherKey(key);
  return other == null
      ? Err(
          AppException(
            'error_rsa_not_coprime',
            fields: {'field': field, 'phi': '${primes.phi}'},
          ),
        )
      : Ok((key: key, other: other));
});
