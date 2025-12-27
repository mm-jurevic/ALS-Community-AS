mixin bool isValidBlockingHit(FHitResult Self) {
    return Self.bBlockingHit && !Self.bStartPenetrating;
}