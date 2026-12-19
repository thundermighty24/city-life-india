#pragma once

#include "CoreMinimal.h"
#include "GameFramework/HUD.h"
#include "CityLifeIndiaHUD.generated.h"

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaHUD : public AHUD
{
    GENERATED_BODY()

public:
    virtual void DrawHUD() override;
};
