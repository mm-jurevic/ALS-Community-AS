namespace CameraMgrUtils {
    FVector CalculateAxisIndependentLag(FVector CurrentLocation, FVector TargetLocation, FRotator CameraRotation, FVector LagSpeeds, float DeltaTime) {
        auto RotationCopy = CameraRotation;
        RotationCopy.Roll = 0;
        RotationCopy.Pitch = 0;

        const FVector UnrotatedCurLoc = RotationCopy.UnrotateVector(CurrentLocation);
        const FVector UnrotatedTargetLoc = RotationCopy.UnrotateVector(TargetLocation);
        const FVector ResultVector(Math::FInterpTo(UnrotatedCurLoc.X, UnrotatedTargetLoc.X, DeltaTime, LagSpeeds.X),
                                   Math::FInterpTo(UnrotatedCurLoc.Y, UnrotatedTargetLoc.Y, DeltaTime, LagSpeeds.Y),
                                   Math::FInterpTo(UnrotatedCurLoc.Z, UnrotatedTargetLoc.Z, DeltaTime, LagSpeeds.Z));

        return RotationCopy.RotateVector(ResultVector);
    }

} // namespace CameraMgrUtils
