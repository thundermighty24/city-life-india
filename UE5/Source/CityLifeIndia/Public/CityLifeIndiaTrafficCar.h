#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaTrafficCar.generated.h"

class ACityLifeIndiaTrafficSignal;
class USceneComponent;
class UStaticMeshComponent;

enum class ECityLifeTrafficVehicleStyle : uint8
{
    Car,
    AutoRickshaw,
    CityBus
};

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaTrafficCar : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaTrafficCar();

    virtual void Tick(float DeltaSeconds) override;
    void SetRoute(const TArray<FVector>& InRoute, const FLinearColor& PaintColor, float InSpeed, ECityLifeTrafficVehicleStyle VehicleStyle = ECityLifeTrafficVehicleStyle::Car);

protected:
    virtual void BeginPlay() override;

private:
    UPROPERTY(VisibleAnywhere, Category = "Traffic")
    TObjectPtr<USceneComponent> SceneRoot;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> BodyVisual;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> CabinVisual;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> WheelFrontLeft;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> WheelFrontRight;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> WheelRearLeft;

    UPROPERTY(VisibleAnywhere, Category = "Traffic|Visual")
    TObjectPtr<UStaticMeshComponent> WheelRearRight;

    TWeakObjectPtr<ACityLifeIndiaTrafficSignal> TrafficSignal;
    TArray<FVector> RoutePoints;
    int32 CurrentWaypoint = 0;
    float CruiseSpeed = 360.0f;
};
