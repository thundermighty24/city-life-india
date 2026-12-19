#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaWorldBuilder.generated.h"

class UStaticMesh;
class UStaticMeshComponent;
class UMaterialInterface;
class UWorld;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaWorldBuilder : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaWorldBuilder();

protected:
    virtual void BeginPlay() override;

private:
    void BuildCoastalTown();
    void BuildOutdoorLighting(UWorld* World);
    UStaticMeshComponent* AddBox(const TCHAR* Name, const FVector& Location, const FVector& Dimensions, const FLinearColor& Color, bool bBlocksPlayer = true);
    void AddBuilding(const TCHAR* Name, const FVector& Location, float Width, float Depth, float Height, const FLinearColor& FacadeColor);
    void AddMarketStall(const TCHAR* Name, const FVector& Location, const FLinearColor& AwningColor);

    UPROPERTY()
    TObjectPtr<UStaticMesh> CubeMesh;

    UPROPERTY()
    TObjectPtr<UMaterialInterface> BaseMaterial;
};
