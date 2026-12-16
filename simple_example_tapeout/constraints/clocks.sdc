# Example periods in ns from the supplied simulation only.
create_clock -name sysclk -period 2.000 [get_ports sysclk]
create_clock -name tck -period 20.000 [get_ports tck]
