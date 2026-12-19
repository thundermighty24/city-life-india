#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaInteractionPoint.generated.h"

class USceneComponent;
class UStaticMeshComponent;
class UMaterialInstanceDynamic;

enum class ECityLifeInteractionType : uint8
{
    ShopCounter,
    FriendlyNpc,
    NoticeBoard
};

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaInteractionPoint : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaInteractionPoint();

    void ConfigureInteraction(const FString& InDisplayName, ECityLifeInteractionType InType, const FLinearColor& MarkerColor);
    bool Interact(AActor* InteractingActor) const;

private:
    UPROPERTY(VisibleAnywhere, Category = "Interaction")
    TObjectPtr<USceneComponent> SceneRoot;

    UPROPERTY(VisibleAnywhere, Category = "Interaction")
    TObjectPtr<UStaticMeshComponent> MarkerVisual;

    UPROPERTY(Transient)
    TObjectPtr<UMaterialInstanceDynamic> MarkerMaterial;

    FString DisplayName = TEXT("Interaction");
    ECityLifeInteractionType InteractionType = ECityLifeInteractionType::NoticeBoard;
};
