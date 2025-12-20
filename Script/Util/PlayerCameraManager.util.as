namespace CameraMgrUtils {
    FVector CalculateAxisIndependentLag(FVector currentLocation, FVector targetLocation, FRotator cameraRotation, FVector lagSpeeds, float deltaTime) {
        auto rotationCopy = cameraRotation;
        rotationCopy.Roll = 0;
        rotationCopy.Pitch = 0;

        const FVector UnrotatedCurLoc = rotationCopy.UnrotateVector(currentLocation);
        const FVector UnrotatedTargetLoc = rotationCopy.UnrotateVector(targetLocation);
        const FVector ResultVector(Math::FInterpTo(UnrotatedCurLoc.X, UnrotatedTargetLoc.X, deltaTime, lagSpeeds.X),
                                   Math::FInterpTo(UnrotatedCurLoc.Y, UnrotatedTargetLoc.Y, deltaTime, lagSpeeds.Y),
                                   Math::FInterpTo(UnrotatedCurLoc.Z, UnrotatedTargetLoc.Z, deltaTime, lagSpeeds.Z));

        return rotationCopy.RotateVector(ResultVector);
    }

} // namespace CameraMgr
