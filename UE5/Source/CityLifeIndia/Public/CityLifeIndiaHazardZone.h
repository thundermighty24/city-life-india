#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "TimerManager.h"
#include "CityLifeIndiaHazardZone.generated.h"

class APawn;
class UBoxComponent;
class UStaticMeshComponent;
class UPrimitiveComponent;
class UMaterialInstanceDynamic;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaHazardZone : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaHazardZone();

protected:
    virtual void BeginPlay() override;

private:
    UFUNCTION()
    void HandleDamageBeginOverlap(
        UPrimitiveComponent* OverlappedComponent,
        AActor* OtherActor,
        UPrimitiveComponent* OtherComp,
        int32 OtherBodyIndex,
        bool bFromSweep,
        const FHitResult& SweepResult);

    UFUNCTION()
    void HandleDamageEndOverlap(
        UPrimitiveComponent* OverlappedComponent,
        AActor* OtherActor,
        UPrimitiveComponent* OtherComp,
        int32 OtherBodyIndex);

    void ApplyDamagePulse();

    UPROPERTY(VisibleAnywhere, Category = "Hazard")
    TObjectPtr<UBoxComponent> DamageVolume;

    UPROPERTY(VisibleAnywhere, Category = "Hazard|Visual")
    TObjectPtr<UStaticMeshComponent> WarningMarker;

    UPROPERTY(Transient)
    TObjectPtr<UMaterialInstanceDynamic> WarningMaterial;

    UPROPERTY(EditDefaultsOnly, Category = "Hazard")
    int32 DamagePerPulse = 8;

    UPROPERTY(EditDefaultsOnly, Category = "Hazard")
    float DamageInterval = 1.5f;

    TWeakObjectPtr<APawn> TargetPawn;
    FTimerHandle DamageTimer;
    bool bZeroHealthWarningShown = false;
};
