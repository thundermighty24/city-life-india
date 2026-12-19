#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaPedestrian.generated.h"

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
    int32 CurrentWaypoint = 0;
    float WalkSpeed = 115.0f;
};
