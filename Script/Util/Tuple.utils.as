namespace Utils {
    FIntPoint GetPositionFromIndex(int index, int columns) {
        return FIntPoint(index % columns, index / columns /* Math::IntegerDivisionTrunc(index, columns) */);
    }

    bool IsWithinBounds(FVector2D boundaryPos, FVector2D boundarySize, FVector2D location) {
        return location.X >= boundaryPos.X && location.X <= (boundaryPos.X + boundarySize.X) && location.Y >= boundaryPos.Y && location.Y <= (boundaryPos.Y + boundarySize.Y);
    }

    const FVector2D GetClampedPosition(FVector2D boundaryPos, FVector2D boundarySize, FVector2D location) {

        FVector2D clampedPosition = location;

        // Adjust horizontal position to ensure that the widget stays within the boundary
        if (location.X + boundarySize.X > boundaryPos.X) { // Widget exceeds the right edge

            clampedPosition.X = boundaryPos.X - boundarySize.X;
        }

        if (location.X < 0.f) { // Widget exceeds the left edge
            clampedPosition.X = 0.0;
        }

        // Adjust vertical position to ensure that the widget stays within the boundary
        if (location.Y + boundarySize.Y > boundaryPos.Y) { // Widget exceeds the bottom edge

            clampedPosition.Y = boundaryPos.Y - boundarySize.Y;
        }

        if (location.Y < 0.0) { // Widget exceeds the top edge

            clampedPosition.Y = 0.0;
        }

        return clampedPosition;
    }
} // namespace Utils

mixin int GetIndexFromPosition(FIntPoint Position, const int32 Columns) {
    return Position.X + Columns * Position.Y;
}

mixin FVector2f toVector2f(FVector2D self) {
    return FVector2f(self.X, self.Y);
}

mixin FVector2f toVector2f(const FIntPoint self) {
    return FVector2f(self.X, self.Y);
}


mixin FVector2D toVector2D(FIntPoint self) {
    return FVector2D(self.X, self.Y);
}

mixin float length(FVector self) {
    return self.Size();
}

mixin FVector getRotationXVector(FRotator self) {
    return self.Vector();
}

mixin bool isNearZeroVec(FVector self, float tolerance = 0.0001) {
    return self.Equals(FVector::ZeroVector, tolerance);
}

mixin FLinearColor lerp(FLinearColor self, FLinearColor other, float alpha) {
    return Math::Lerp(self, other, alpha);
}