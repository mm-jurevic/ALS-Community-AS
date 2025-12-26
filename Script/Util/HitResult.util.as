mixin bool isValidBlockingHit(FHitResult self) {
    return self.bBlockingHit && !self.bStartPenetrating;
}