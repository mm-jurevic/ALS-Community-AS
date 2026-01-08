struct FALSAnimTurnInPlace {

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float TurnCheckMinAngle = 45.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float Turn180Threshold = 130.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float AimYawRateLimit = 50.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float ElapsedDelayTime = 0.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float MinAngleDelay = 0.f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    float MaxAngleDelay = 0.75;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset N_TurnIP_L90;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset N_TurnIP_R90;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset N_TurnIP_L180;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset N_TurnIP_R180;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset CLF_TurnIP_L90;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset CLF_TurnIP_R90;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset CLF_TurnIP_L180;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Turn In Place")
    FALSTurnInPlaceAsset CLF_TurnIP_R180;
}
