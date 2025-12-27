namespace Utils {
    FIntPoint GetPositionFromIndex(int Index, int Columns) { return FIntPoint(Math::IntegerDivisionTrunc(Index, Columns) /* % */, Index / Columns); }

    bool IsWithinBounds(FVector2D BoundaryPos, FVector2D BoundarySize, FVector2D Location) {
        return Location.X >= BoundaryPos.X && Location.X <= (BoundaryPos.X + BoundarySize.X) && Location.Y >= BoundaryPos.Y && Location.Y <= (BoundaryPos.Y + BoundarySize.Y);
    }

    const FVector2D GetClampedPosition(FVector2D BoundaryPos, FVector2D BoundarySize, FVector2D Location) {

        FVector2D ClampedPosition = Location;

        // Adjust horizontal position to ensure that the widget stays within the boundary
        if (Location.X + BoundarySize.X > BoundaryPos.X) { // Widget exceeds the right edge

            ClampedPosition.X = BoundaryPos.X - BoundarySize.X;
        }

        if (Location.X < 0.f) { // Widget exceeds the left edge
            ClampedPosition.X = 0.0;
        }

        // Adjust vertical position to ensure that the widget stays within the boundary
        if (Location.Y + BoundarySize.Y > BoundaryPos.Y) { // Widget exceeds the bottom edge

            ClampedPosition.Y = BoundaryPos.Y - BoundarySize.Y;
        }

        if (Location.Y < 0.0) { // Widget exceeds the top edge

            ClampedPosition.Y = 0.0;
        }

        return ClampedPosition;
    }
} // namespace Utils

mixin int GetIndexFromPosition(FIntPoint Position, const int32 Columns) { return Position.X + Columns * Position.Y; }

mixin FVector2f toVector2f(FVector2D Self) { return FVector2f(Self.X, Self.Y); }
mixin FVector2f toVector2f(const FIntPoint Self) { return FVector2f(Self.X, Self.Y); }
mixin FVector2D toVector2D(FIntPoint Self) { return FVector2D(Self.X, Self.Y); }

mixin float length(FVector Self) { return Self.Size(); }

mixin FVector getRotationXVector(FRotator Self) { return Self.Vector(); }

mixin bool isNearZeroVec(FVector Self, float Tolerance = 0.0001) { return Self.Equals(FVector::ZeroVector, Tolerance); }

mixin FLinearColor lerp(FLinearColor Self, FLinearColor Other, float Alpha) { return Math::Lerp(Self, Other, Alpha); }
