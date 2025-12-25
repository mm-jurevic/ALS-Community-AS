struct FFootstepParams {

    FName FootSocketName;
    ETraceTypeQuery TraceChannel;
    EDrawDebugTrace DrawDebugType;
    float TraceLength;

    bool bSpawnDecal;
    bool bMirrorDecalX;
    bool bMirrorDecalY;
    bool bMirrorDecalZ;

    bool bSpawnSound;
    FName SoundParameterName;
    EALSFootstepType FootstepType;
    bool bOverrideMaskCurve;
    float VolumeMultiplier;
    float PitchMultiplier;

    bool bSpawnNiagara;
}
