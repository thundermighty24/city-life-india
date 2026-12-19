#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "CityLifeIndiaGameMode.generated.h"

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaGameMode : public AGameModeBase
{
    GENERATED_BODY()

public:
    ACityLifeIndiaGameMode();

protected:
    virtual void BeginPlay() override;
};
