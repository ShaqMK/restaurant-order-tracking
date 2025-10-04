"""Single Order Tracking for a Restaurant."""

import random;
import from byllm.llm {Model}


glob llm = Model(model_name="gemini/gemini-2.0-flash", verbose=False);


def generate_customer_status(item: str, status: str) -> str by llm();


node order_stage {
    has stage_name: str;
}


walker OrderAgent {
    has item_name: str;
    has customer_id: int;

    can start with `root entry;
    can process_stage with order_stage entry;
}


with entry {
    
    start = root ++> order_stage(stage_name="PLACED");
    prep = start ++> order_stage(stage_name="PREPARING");
    ready = prep ++> order_stage(stage_name="READY");
    ready ++> order_stage(stage_name="DELIVERED");

    
    OrderAgent(item_name="French Fries", customer_id=201) spawn root;
    OrderAgent(item_name="Chapati & Beef", customer_id=202) spawn root;
}


impl OrderAgent.start {
    visit [root --> (`?order_stage)];
}

impl OrderAgent.process_stage {
    current_stage = here.stage_name;
    status_message = generate_customer_status(self.item_name, current_stage);
    print(f"CUSTOMER {self.customer_id} ({current_stage}): {status_message}");

    
    if current_stage != "DELIVERED" {
        input(f"--- Press ENTER to move {self.item_name} to the next stage... ---");
        visit [-->];
    } else {
        print(f"Order {self.item_name} workflow complete.");
        disengage; 
    }
}