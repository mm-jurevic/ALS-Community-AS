namespace ALSMath {

    bool AngleInRange(float angle, float minAngle, float maxAngle, float buffer, bool increaseBuffer) {
        return angle >= minAngle + (increaseBuffer ? -buffer : buffer) && angle <= maxAngle + (increaseBuffer ? buffer : -buffer);
    }

    EALSMovementDirection CalculateQuadrant(EALSMovementDirection current, float FRThreshold, float FLThreshold, float BRThreshold, float BLThreshold, float buffer, float angle) {
        // Take the input angle and determine its quadrant (direction). Use the current Movement Direction to increase or
        // decrease the buffers on the angle ranges for each quadrant.
        if (AngleInRange(angle, FLThreshold, FRThreshold, buffer, current != EALSMovementDirection::Forward && current != EALSMovementDirection::Backward)) {
            return EALSMovementDirection::Forward;
        }

        if (AngleInRange(angle, FRThreshold, BRThreshold, buffer, current != EALSMovementDirection::Right && current != EALSMovementDirection::Left)) {
            return EALSMovementDirection::Right;
        }

        if (AngleInRange(angle, BLThreshold, FLThreshold, buffer, current != EALSMovementDirection::Right && current != EALSMovementDirection::Left)) {
            return EALSMovementDirection::Left;
        }

        return EALSMovementDirection::Backward;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FTransform MantleComponentLocalToWorld(FComponentAndTransform compAndTransform) {
        const FTransform InverseTransform = compAndTransform.Component.WorldTransform.Inverse();
        const FVector Location = InverseTransform.InverseTransformPosition(compAndTransform.Transform.GetLocation());
        const FQuat Quat = InverseTransform.InverseTransformRotation(compAndTransform.Transform.GetRotation());
        const FVector Scale = InverseTransform.InverseTransformPosition(compAndTransform.Transform.GetScale3D());

        return FTransform(Quat, Location, Scale);
    }

    // TODO: rename
    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FTransform TransformSubAS(FTransform T1, FTransform T2) { return FTransform(T1.Rotation.Rotator() - T2.Rotation.Rotator(), T1.Location - T2.Location, T1.Scale3D - T2.Scale3D); }

    // TODO: rename
    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FTransform TransformAddAS(const FTransform& T1, const FTransform& T2) {
        return FTransform(T1.GetRotation().Rotator() + T2.GetRotation().Rotator(), T1.GetLocation() + T2.GetLocation(), T1.GetScale3D() + T2.GetScale3D());
    }

    // TODO: rename
    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FVector GetCapsuleBaseLocationAS(float zOffset, UCapsuleComponent capsule) { return capsule.WorldLocation - capsule.UpVector * (capsule.ScaledCapsuleHalfHeight + zOffset); }

    // TODO: rename
    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FVector GetCapsuleLocationFromBaseAS(FVector baseLocation, float zOffset, UCapsuleComponent capsule) {
        return FVector(baseLocation.X, baseLocation.Y, baseLocation.Z + capsule.GetScaledCapsuleHalfHeight() + zOffset);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    bool CapsuleHasRoomCheckAS(UCapsuleComponent capsule, FVector targetLocation, float heightOffset, float radiusOffset, EDrawDebugTrace debugType = EDrawDebugTrace::None, bool drawDebugTrace = false) {

        // Perform a trace to see if the capsule has room to be at the target location.
        const float ZTarget = capsule.GetScaledCapsuleHalfHeight_WithoutHemisphere() - radiusOffset + heightOffset;
        FVector traceStart = targetLocation;
        traceStart.Z += ZTarget;
        FVector traceEnd = targetLocation;
        traceEnd.Z -= ZTarget;
        const float radius = capsule.GetUnscaledCapsuleRadius() + radiusOffset;

        const UWorld world = capsule.GetWorld();
        check(world.isValid(), "World invalid");

        TArray<AActor> actorsToIgnore;
        actorsToIgnore.Add(capsule.GetOwner());

        FHitResult hitResult;
        const bool bHit = System::SphereTraceSingle(traceStart,
                                                    traceEnd,
                                                    radius,
                                                    UCollisionProfile::ConvertToTraceType(ECollisionChannel::Visibility),
                                                    false,
                                                    actorsToIgnore,
                                                    EDrawDebugTrace::None,
                                                    hitResult,
                                                    true);

        if (drawDebugTrace) {
            const FCollisionShape sphereCollisionShape = FCollisionShape::MakeSphere(radius);
            DebugUtils::DrawDebugSphereTraceSingle(traceStart,
                                                   traceEnd,
                                                   sphereCollisionShape,
                                                   debugType,
                                                   bHit,
                                                   hitResult,
                                                   FLinearColor(0.130706f, 0.896269f, 0.144582f, 1.0f), // light green
                                                   FLinearColor(0.932733f, 0.29136f, 1.0f, 1.0f), // light purple
                                                   1.0f);
        }

        return !(hitResult.bBlockingHit || hitResult.bStartPenetrating);
    }

} // namespace ALSMath
