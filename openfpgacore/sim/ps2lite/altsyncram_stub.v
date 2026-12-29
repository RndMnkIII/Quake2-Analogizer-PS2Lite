module altsyncram #(parameter operation_mode="", parameter address_aclr_b="", parameter address_reg_b="", parameter width_a=1, parameter width_b=1, parameter widthad_a=1, parameter widthad_b=1, parameter numwords_a=1, parameter numwords_b=1, parameter clock_enable_input_a="", parameter clock_enable_input_b="", parameter clock_enable_output_b="", parameter outdata_reg_b="", parameter intended_device_family="", parameter lpm_type="", parameter power_up_uninitialized="")
 (input clock0, clock1, input [9:0] address_a, address_b, input [23:0] data_a, data_b, input wren_a, wren_b, aclr0, aclr1, addressstall_a, addressstall_b, byteena_a, byteena_b, clocken0, clocken1, clocken2, clocken3, rden_a, rden_b, output [2:0] eccstatus, output [23:0] q_a, q_b);
  assign q_b=0; assign q_a=0;
endmodule
