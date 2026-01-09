mixin bool IsValidBlockingHit(FHitResult Self) {
    return Self.bBlockingHit && !Self.bStartPenetrating;
}