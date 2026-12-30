#include "plugin.h"
#include "sweqml.h"
#include <qqml.h>

bool RunikSwePlugin::registrar()
{
    return qmlRegisterType<SweQml>("runik.Swe", 1, 0, "Swe") >= 0;
}
