mixin FVector getPawnViewLocation(APawn Self) { return Self.GetActorLocation() + FVector(0, 0, Self.BaseEyeHeight); }
