namespace DebugUtils {
    /** Util for drawing result of single line trace  */
    void DrawDebugLineTraceSingle(
        const FVector& Start, const FVector& End, EDrawDebugTrace DrawDebugType, bool bHit, const FHitResult& OutHit, FLinearColor TraceColor, FLinearColor TraceHitColor, float DrawTime) {

        if (DrawDebugType != EDrawDebugTrace::None) {
            // bool bPersistent = DrawDebugType == EDrawDebugTrace::Persistent;
            float LifeTime = (DrawDebugType == EDrawDebugTrace::ForDuration) ? DrawTime : 0.f;

            if (bHit && OutHit.bBlockingHit) {
                // Red up to the blocking hit, green thereafter
                System::DrawDebugLine(Start, OutHit.ImpactPoint, TraceColor, LifeTime);
                System::DrawDebugLine(OutHit.ImpactPoint, End, TraceHitColor, LifeTime);
                System::DrawDebugPoint(OutHit.ImpactPoint, 16.0f, TraceColor, LifeTime);
            } else {
                // no hit means all red
                System::DrawDebugLine(Start, End, TraceColor, LifeTime);
            }
        }
    }

    void DrawDebugCapsuleTraceSingle(const FVector& Start,
                                     const FVector& End,
                                     const FCollisionShape& CollisionShape,
                                     EDrawDebugTrace DrawDebugType,
                                     bool bHit,
                                     const FHitResult& OutHit,
                                     FLinearColor TraceColor,
                                     FLinearColor TraceHitColor,
                                     float DrawTime) {

        if (DrawDebugType != EDrawDebugTrace::None) {
            // bool bPersistent = DrawDebugType == EDrawDebugTrace::Persistent;
            float LifeTime = (DrawDebugType == EDrawDebugTrace::ForDuration) ? DrawTime : 0.f;

            if (bHit && OutHit.bBlockingHit) {
                // Red up to the blocking hit, green thereafter
                System::DrawDebugCapsule(Start, CollisionShape.GetCapsuleHalfHeight(), CollisionShape.GetCapsuleRadius(), FRotator(), TraceColor, LifeTime);
                System::DrawDebugCapsule(OutHit.Location, CollisionShape.GetCapsuleHalfHeight(), CollisionShape.GetCapsuleRadius(), FRotator(), TraceColor, LifeTime);
                System::DrawDebugLine(Start, OutHit.Location, TraceColor, LifeTime);
                System::DrawDebugPoint(OutHit.ImpactPoint, 16.0f, TraceColor, LifeTime);

                System::DrawDebugCapsule(End, CollisionShape.GetCapsuleHalfHeight(), CollisionShape.GetCapsuleRadius(), FRotator(), TraceHitColor, LifeTime);
                System::DrawDebugLine(OutHit.Location, End, TraceHitColor, LifeTime);
            } else {
                // no hit means all red
                System::DrawDebugCapsule(Start, CollisionShape.GetCapsuleHalfHeight(), CollisionShape.GetCapsuleRadius(), FRotator(), TraceColor, LifeTime);
                System::DrawDebugCapsule(End, CollisionShape.GetCapsuleHalfHeight(), CollisionShape.GetCapsuleRadius(), FRotator(), TraceColor, LifeTime);
                System::DrawDebugLine(Start, End, TraceColor, LifeTime);
            }
        }
    }

    void DrawDebugSphereTraceSingle(const FVector& Start,
                                    const FVector& End,
                                    const FCollisionShape& CollisionShape,
                                    EDrawDebugTrace DrawDebugType,
                                    bool bHit,
                                    const FHitResult& OutHit,
                                    FLinearColor TraceColor,
                                    FLinearColor TraceHitColor,
                                    float DrawTime) {

        if (DrawDebugType != EDrawDebugTrace::None) {
            bool bPersistent = DrawDebugType == EDrawDebugTrace::Persistent;
            float LifeTime = (DrawDebugType == EDrawDebugTrace::ForDuration) ? DrawTime : 0.f;

            if (bHit && OutHit.bBlockingHit) {
                // Red up to the blocking hit, green thereafter
                DrawDebugSweptSphere(Start, OutHit.Location, CollisionShape.GetSphereRadius(), TraceColor, LifeTime);
                DrawDebugSweptSphere(OutHit.Location, End, CollisionShape.GetSphereRadius(), TraceHitColor, LifeTime);
                System::DrawDebugPoint(OutHit.ImpactPoint, 16.0f, TraceColor, LifeTime);
            } else {
                // no hit means all red
                DrawDebugSweptSphere(Start, End, CollisionShape.GetSphereRadius(), TraceColor, LifeTime);
            }
        }
    }

    void DrawDebugSweptSphere(FVector Start, FVector End, float Radius, FLinearColor Color, float LifeTime = -1.f, uint8 DepthPriority = 0) {

        FVector TraceVec = End - Start;
        float Dist = TraceVec.Size();

        FVector Center = Start + TraceVec * 0.5f;
        float HalfHeight = (Dist * 0.5f) + Radius;

        auto CapsuleRot = FRotator::MakeFromZ(TraceVec);
        System::DrawDebugCapsule(Center, HalfHeight, Radius, CapsuleRot, Color, LifeTime, DepthPriority);
    }
} // namespace DebugUtils
