mixin float Length(FVector Self) { return Self.Size(); }

mixin FVector GetRotationXVector(FRotator Self) { return Self.Vector(); }

mixin bool IsNearZeroVec(FVector Self, float Tolerance = 0.0001) { return Self.Equals(FVector::ZeroVector, Tolerance); }

mixin FLinearColor Lerp(FLinearColor Self, FLinearColor Other, float Alpha) { return Math::Lerp(Self, Other, Alpha); }
