within TRANSFORM.Fluid.Pipes.Examples;
package FluidConduction "Tests of the heat conduction in the fluid along GenericPipe_MultiTransferSurface"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Pipes of constant-property liquid sodium with heat conduction in the fluid between neighboring volumes (<code>FluidConduction</code> set to <code>Conduction</code>). The examples check the heat flow and the temperatures against values computed from the parameters: steady conduction without flow, the decay of a temperature step in a closed pipe, conduction against the flow, and the heat flow of <code>nParallel</code> pipes.</p>
</html>"));
end FluidConduction;
