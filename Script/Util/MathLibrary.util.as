namespace ALSMath {

    bool AngleInRange(float Angle, float MinAngle, float MaxAngle, float Buffer, bool IncreaseBuffer) {
        return Angle >= MinAngle + (IncreaseBuffer ? -Buffer : Buffer) && Angle <= MaxAngle + (IncreaseBuffer ? Buffer : -Buffer);
    }

    EALSMovementDirection CalculateQuadrant(EALSMovementDirection Current, float FRThreshold, float FLThreshold, float BRThreshold, float BLThreshold, float Buffer, float Angle) {
        // Take the input angle and determine its quadrant (direction). Use the current Movement Direction to increase or
        // decrease the buffers on the angle ranges for each quadrant.
        if (AngleInRange(Angle, FLThreshold, FRThreshold, Buffer, Current != EALSMovementDirection::Forward && Current != EALSMovementDirection::Backward)) {
            return EALSMovementDirection::Forward;
        }

        if (AngleInRange(Angle, FRThreshold, BRThreshold, Buffer, Current != EALSMovementDirection::Right && Current != EALSMovementDirection::Left)) {
            return EALSMovementDirection::Right;
        }

        if (AngleInRange(Angle, BLThreshold, FLThreshold, Buffer, Current != EALSMovementDirection::Right && Current != EALSMovementDirection::Left)) {
            return EALSMovementDirection::Left;
        }

        return EALSMovementDirection::Backward;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FTransform MantleComponentLocalToWorld(FComponentAndTransform CompAndTransform) {
        const FTransform InverseTransform = CompAndTransform.Component.WorldTransform.Inverse();
        const FVector Location = InverseTransform.InverseTransformPosition(CompAndTransform.Transform.GetLocation());
        const FQuat Quat = InverseTransform.InverseTransformRotation(CompAndTransform.Transform.GetRotation());
        const FVector Scale = InverseTransform.InverseTransformPosition(CompAndTransform.Transform.GetScale3D());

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
    FVector GetCapsuleBaseLocationAS(float ZOffset, UCapsuleComponent Capsule) { return Capsule.WorldLocation - Capsule.UpVector * (Capsule.ScaledCapsuleHalfHeight + ZOffset); }

    // TODO: rename
    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    FVector GetCapsuleLocationFromBaseAS(FVector BaseLocation, float ZOffset, UCapsuleComponent Capsule) {
        return FVector(BaseLocation.X, BaseLocation.Y, BaseLocation.Z + Capsule.GetScaledCapsuleHalfHeight() + ZOffset);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Math Utils")
    bool CapsuleHasRoomCheckAS(UCapsuleComponent Capsule, FVector TargetLocation, float HeightOffset, float RadiusOffset, EDrawDebugTrace DebugType = EDrawDebugTrace::None, bool DrawDebugTrace = false) {

        // Perform a trace to see if the capsule has room to be at the target location.
        const float ZTarget = Capsule.GetScaledCapsuleHalfHeight_WithoutHemisphere() - RadiusOffset + HeightOffset;
        FVector TraceStart = TargetLocation;
        TraceStart.Z += ZTarget;
        FVector TraceEnd = TargetLocation;
        TraceEnd.Z -= ZTarget;
        const float Radius = Capsule.GetUnscaledCapsuleRadius() + RadiusOffset;

        TArray<AActor> ActorsToIgnore;
        ActorsToIgnore.Add(Capsule.GetOwner());

        FHitResult HitResult;
        const bool bHit = System::SphereTraceSingle(TraceStart,
                                                    TraceEnd,
                                                    Radius,
                                                    UCollisionProfile::ConvertToTraceType(ECollisionChannel::Visibility),
                                                    false,
                                                    ActorsToIgnore,
                                                    EDrawDebugTrace::None,
                                                    HitResult,
                                                    true);

        if (DrawDebugTrace) {
            const FCollisionShape SphereCollisionShape = FCollisionShape::MakeSphere(Radius);
            DebugUtils::DrawDebugSphereTraceSingle(TraceStart,
                                                   TraceEnd,
                                                   SphereCollisionShape,
                                                   DebugType,
                                                   bHit,
                                                   HitResult,
                                                   FLinearColor(0.130706f, 0.896269f, 0.144582f, 1.0f), // light green
                                                   FLinearColor(0.932733f, 0.29136f, 1.0f, 1.0f), // light purple
                                                   1.0f);
        }

        return !(HitResult.bBlockingHit || HitResult.bStartPenetrating);
    }

} // namespace ALSMath
