import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

@cocotb.test()
async def test_uart_tx(dut):
    cocotb.start_soon(Clock(dut.clk, 20, unit="ns").start())
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # wait for the start bit
    for _ in range(10000):
        if int(dut.uo_out.value) & 1 == 0:
            break
        await ClockCycles(dut.clk, 1)

    await ClockCycles(dut.clk, 217)  # middle of start bit
    bits = []
    for _ in range(10):
        bits.append(int(dut.uo_out.value) & 1)
        await ClockCycles(dut.clk, 434)

    assert bits[0] == 0, "bad start bit"
    assert bits[9] == 1, "bad stop bit"
    byte = sum(b << i for i, b in enumerate(bits[1:9]))
    assert byte == 0x41, f"got {byte:#x}"