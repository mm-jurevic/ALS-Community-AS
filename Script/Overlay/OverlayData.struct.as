struct FOverlayDataTableRow {
    UPROPERTY() TSubclassOf<UOverlayBaseAnim> AnimClass;
    UPROPERTY() USkeletalMesh ObjectSkeletalMesh;
    UPROPERTY() UStaticMesh ObjectStaticMesh;
    UPROPERTY() UClass ObjectAnimation;
    UPROPERTY() bool bLeftHand;
}