#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaTrafficSignal.generated.h"

class USceneComponent;
class UStaticMeshComponent;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaTrafficSignal : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaTrafficSignal();

    virtual void Tick(float DeltaSeconds) override;

    bool IsEastWestGreen() const;
    bool IsNorthSouthGreen() const;
    bool CanPedestriansCrossEastWestRoad() const;
    bool CanPedestriansCrossNorthSouthRoad() const;
    FString GetPhaseDescription() const;

protected:
    virtual void BeginPlay() override;

private:
    enum class ESignalPhase : uint8
    {
        EastWestGreen,
        EastWestAmber,
        NorthSouthGreen,
        NorthSouthAmber
    };

    void AdvancePhase();
    void UpdateSignalVisuals();

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal")
    TObjectPtr<USceneComponent> SceneRoot;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> PoleVisual;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> SignalHeadVisual;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> EastWestRedLamp;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> EastWestAmberLamp;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> EastWestGreenLamp;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> NorthSouthRedLamp;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> NorthSouthAmberLamp;

    UPROPERTY(VisibleAnywhere, Category = "Traffic Signal|Visual")
    TObjectPtr<UStaticMeshComponent> NorthSouthGreenLamp;

    ESignalPhase CurrentPhase = ESignalPhase::EastWestGreen;
    float PhaseElapsed = 0.0f;
    float EastWestGreenDuration = 12.0f;
    float AmberDuration = 2.0f;
    float NorthSouthGreenDuration = 10.0f;
};
