#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "CityLifeIndiaPlayerController.generated.h"

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaPlayerController : public APlayerController
{
    GENERATED_BODY()

protected:
    virtual void SetupInputComponent() override;

private:
    void SaveProgressInput();
    void LoadProgressInput();
};
