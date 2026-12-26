/// Pure scoring and physical card validation for Pişti.
class PistiPoints {
  const PistiPoints(
      {this.pisti = 10,
      this.valePisti = 20,
      this.ace = 1,
      this.jack = 1,
      this.sinek2 = 2,
      this.karo10 = 3,
      this.mostCards = 3});
  final int pisti, valePisti, ace, jack, sinek2, karo10, mostCards;
  int cardPointsTotal({bool mostCardsAwarded = true}) =>
      4 * ace + 4 * jack + sinek2 + karo10 + (mostCardsAwarded ? mostCards : 0);
}

class PistiSideInput {
  const PistiSideInput(
      {this.pistiCount = 0,
      this.valePistiCount = 0,
      this.aceCount = 0,
      this.jackCount = 0,
      this.hasSinek2 = false,
      this.hasKaro10 = false,
      this.mostCards = false,
      this.cardsTaken});
  final int pistiCount, valePistiCount, aceCount, jackCount;
  final bool hasSinek2, hasKaro10, mostCards;
  final int? cardsTaken;
  PistiSideInput copyWith(
          {int? pistiCount,
          int? valePistiCount,
          int? aceCount,
          int? jackCount,
          bool? hasSinek2,
          bool? hasKaro10,
          bool? mostCards,
          int? cardsTaken}) =>
      PistiSideInput(
        pistiCount: pistiCount ?? this.pistiCount,
        valePistiCount: valePistiCount ?? this.valePistiCount,
        aceCount: aceCount ?? this.aceCount,
        jackCount: jackCount ?? this.jackCount,
        hasSinek2: hasSinek2 ?? this.hasSinek2,
        hasKaro10: hasKaro10 ?? this.hasKaro10,
        mostCards: mostCards ?? this.mostCards,
        cardsTaken: cardsTaken ?? this.cardsTaken,
      );
  PistiSideInput withMostCards(bool value) => PistiSideInput(
      pistiCount: pistiCount,
      valePistiCount: valePistiCount,
      aceCount: aceCount,
      jackCount: jackCount,
      hasSinek2: hasSinek2,
      hasKaro10: hasKaro10,
      mostCards: value,
      cardsTaken: cardsTaken);
}

enum PistiValidationError {
  countOutOfRange,
  cardsTotal,
  aceJackTotal,
  specialCard,
  mostCardsDuplicate,
  valePistiJacks,
  cardsTooFew,
  pointsTotal
}

class PistiEngine {
  PistiEngine._();
  static const defaults = PistiPoints();
  static PistiPoints pointsFromConfig(Map<String, String> config) {
    int read(String key, int fallback, int max) =>
        (int.tryParse(config[key] ?? '') ?? fallback).clamp(0, max).toInt();
    return PistiPoints(
        pisti: read('pistiPoints', 10, 100),
        valePisti: read('pistiValePoints', 20, 200),
        ace: read('pistiAcePoints', 1, 20),
        jack: read('pistiJackPoints', 1, 20),
        sinek2: read('pistiSinek2Points', 2, 50),
        karo10: read('pistiKaro10Points', 3, 50),
        mostCards: read('pistiMostCardsPoints', 3, 50));
  }

  static (bool, bool) resolveMostCards(int a, int b) => a > b
      ? (true, false)
      : b > a
          ? (false, true)
          : (false, false);
  static (int, int) scoreHand(PistiSideInput a, PistiSideInput b,
      [PistiPoints points = defaults]) {
    final (mostA, mostB) = a.cardsTaken != null && b.cardsTaken != null
        ? resolveMostCards(a.cardsTaken!, b.cardsTaken!)
        : (a.mostCards, b.mostCards);
    return (
      scoreSide(a.withMostCards(mostA), points),
      scoreSide(b.withMostCards(mostB), points)
    );
  }

  static int scoreSide(PistiSideInput s, [PistiPoints p = defaults]) =>
      s.pistiCount.clamp(0, 26) * p.pisti.clamp(0, 100) +
      s.valePistiCount.clamp(0, 2) * p.valePisti.clamp(0, 200) +
      s.aceCount.clamp(0, 4) * p.ace.clamp(0, 20) +
      s.jackCount.clamp(0, 4) * p.jack.clamp(0, 20) +
      (s.hasSinek2 ? p.sinek2.clamp(0, 50) : 0) +
      (s.hasKaro10 ? p.karo10.clamp(0, 50) : 0) +
      (s.mostCards ? p.mostCards.clamp(0, 50) : 0);

  static Set<PistiValidationError> validate(PistiSideInput a, PistiSideInput b,
      [PistiPoints points = defaults]) {
    final sides = [a, b];
    final errors = <PistiValidationError>{};
    if (sides.any((s) =>
            s.pistiCount < 0 ||
            s.valePistiCount < 0 ||
            s.aceCount < 0 ||
            s.jackCount < 0 ||
            s.pistiCount > 26 ||
            s.valePistiCount > 2 ||
            (s.cardsTaken != null &&
                (s.cardsTaken! < 0 || s.cardsTaken! > 52))) ||
        sides.fold<int>(0, (n, s) => n + s.pistiCount + s.valePistiCount) >
            26 ||
        sides.fold<int>(0, (n, s) => n + s.valePistiCount) > 2) {
      errors.add(PistiValidationError.countOutOfRange);
    }
    final anyCards = sides.any((s) => s.cardsTaken != null);
    final bothCards = sides.every((s) => s.cardsTaken != null);
    if (anyCards &&
        (!bothCards ||
            sides.fold<int>(0, (n, s) => n + (s.cardsTaken ?? 0)) != 52)) {
      errors.add(PistiValidationError.cardsTotal);
    }
    if (a.aceCount + b.aceCount > 4 || a.jackCount + b.jackCount > 4) {
      errors.add(PistiValidationError.aceJackTotal);
    }
    if ([a, b].where((s) => s.hasSinek2).length != 1 ||
        [a, b].where((s) => s.hasKaro10).length != 1) {
      errors.add(PistiValidationError.specialCard);
    }
    if (a.mostCards && b.mostCards) {
      errors.add(PistiValidationError.mostCardsDuplicate);
    }
    if (sides.any((s) => s.valePistiCount * 2 > s.jackCount)) {
      errors.add(PistiValidationError.valePistiJacks);
    }
    if (sides.any((s) {
      final taken = s.cardsTaken;
      if (taken == null) return false;
      final minimum = (s.aceCount +
              s.jackCount +
              (s.hasSinek2 ? 1 : 0) +
              (s.hasKaro10 ? 1 : 0))
          .clamp(0, 1000);
      return taken < minimum || taken < (s.pistiCount + s.valePistiCount) * 2;
    })) {
      errors.add(PistiValidationError.cardsTooFew);
    }
    final tied = bothCards && a.cardsTaken == b.cardsTaken;
    final sharedCardPoints = sides.fold<int>(
        0,
        (sum, s) =>
            sum +
            scoreSide(s, points) -
            s.pistiCount.clamp(0, 26) * points.pisti -
            s.valePistiCount.clamp(0, 2) * points.valePisti);
    if (sharedCardPoints != points.cardPointsTotal(mostCardsAwarded: !tied)) {
      errors.add(PistiValidationError.pointsTotal);
    }
    return errors;
  }
}
