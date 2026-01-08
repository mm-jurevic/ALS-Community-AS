struct FOverlayDataTableRow {

    UPROPERTY() TSubclassOf<UALSCharacterLinkedAnim> AnimClass;
    UPROPERTY() USkeletalMesh ObjectSkeletalMesh;
    UPROPERTY() UStaticMesh ObjectStaticMesh;
    UPROPERTY() UClass ObjectAnimation;
    UPROPERTY() bool bLeftHand;
}