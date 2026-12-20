package dev.neonwilds;

import net.fabricmc.api.ModInitializer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public final class Neonwilds implements ModInitializer {
    public static final String MOD_ID = "neonwilds";
    public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitialize() {
        LOGGER.info("The Veilreach is stirring...");
    }
}
