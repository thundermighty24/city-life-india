#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaPedestrian.generated.h"

class ACityLifeIndiaTrafficSignal;
class USceneComponent;
class UStaticMeshComponent;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaPedestrian : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaPedestrian();

    virtual void Tick(float DeltaSeconds) override;
    void SetRoute(const TArray<FVector>& InRoute, const FLinearColor& ClothingColor, float InWalkSpeed);
    void SetCrosswalkRoute(const TArray<FVector>& InRoute, const FLinearColor& ClothingColor, float InWalkSpeed, ACityLifeIndiaTrafficSignal* InSignal, bool bInCrossesEastWestRoad);

private:
    UPROPERTY(VisibleAnywhere, Category = "Pedestrian")
    TObjectPtr<USceneComponent> SceneRoot;

    UPROPERTY(VisibleAnywhere, Category = "Pedestrian|Visual")
    TObjectPtr<UStaticMeshComponent> BodyVisual;

    UPROPERTY(VisibleAnywhere, Category = "Pedestrian|Visual")
    TObjectPtr<UStaticMeshComponent> HeadVisual;

    UPROPERTY(VisibleAnywhere, Category = "Pedestrian|Visual")
    TObjectPtr<UStaticMeshComponent> LeftLegVisual;

    UPROPERTY(VisibleAnywhere, Category = "Pedestrian|Visual")
    TObjectPtr<UStaticMeshComponent> RightLegVisual;

    TArray<FVector> RoutePoints;
    TWeakObjectPtr<ACityLifeIndiaTrafficSignal> CrossingSignal;
    int32 CurrentWaypoint = 0;
    float WalkSpeed = 115.0f;
    float WalkCycleTime = 0.0f;
    bool bUseSignalControlledCrossing = false;
    bool bPingPongCrossing = false;
    bool bCrossesEastWestRoad = false;
};
