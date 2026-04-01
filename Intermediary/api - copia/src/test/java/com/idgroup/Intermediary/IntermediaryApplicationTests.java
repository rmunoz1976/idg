package com.idgroup.Intermediary;

import com.idgroup.Intermediary.zValidation.Log;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

import static com.idgroup.Intermediary.zConstants.Constants.K_0000;

@SpringBootTest
class IntermediaryApplicationTests {

	@Test
	void contextLoads() {
		Log.debug(K_0000, this, " TEST contextLoads ");
	}

}
