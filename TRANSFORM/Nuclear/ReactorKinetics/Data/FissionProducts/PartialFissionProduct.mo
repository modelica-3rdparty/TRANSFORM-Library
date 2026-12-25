within TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts;
partial record PartialFissionProduct "Base class for fission product records"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("", 0) "Names of the fission products";
  constant String[:] fissionSourceNames = fill("", 0) "Names of the fissile sources";
  constant String[:] fissionTypes = fill("", 0) "Names of the fission types, e.g., thermal and fast";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of fission products (e.g., I/Xe)";
  constant Real C_nominal[nC] = fill(1e14,nC) "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  final constant Integer nFS=size(fissionSourceNames, 1) "# of fissile sources (e.g., U/Pu)";
  final constant Integer nT=size(fissionTypes, 1) "# of fission types (e.g., thermal/fast)";
  // Data
  parameter Real fissionYields[nC,nFS,nT]
    "# of product atoms per fission, by source and type";
  parameter SItf.InverseTime[nC] lambdas "Decay constants for each fission product";
  parameter SI.Energy w_near_decay[nC]=fill(0, nC)
    "Near-field energy released per decay (e.g., beta)";
  parameter SI.Energy w_far_decay[nC]=fill(0, nC)
    "Far-field energy released per decay (e.g., gamma)";
  parameter SI.Area sigmasA[nC]=fill(0, nC)
    "Microscopic absorption cross-section";
  constant Real[nC,nC] parents = fill(0,nC,nC) "# of atoms of the row substance per decay of the column one";
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the data of fission products: names, yields, decay constants, absorption cross-sections, energy per decay and which product decays into which.</p>
<ul>
<li><code>fissionYields[i,j,k]</code>: atoms of product <code>i</code> per fission of source <code>j</code> (U-235, Pu-239, ...) by fission type <code>k</code> (thermal, fast). Give direct yields, not cumulative ones, for a product whose parent is also in the record. Otherwise it is counted twice.</li>
<li><code>parents[i,j]</code>: atoms of product <code>i</code> per decay of product <code>j</code>.</li>
<li><code>w_near_decay</code>, <code>w_far_decay</code>: energy per decay that stays near the place of decay (mean energy of the beta particle, not its maximum) and that travels farther (all gamma rays together). The energy of the neutrinos leaves the reactor and is not part of either.</li>
</ul>
<p><code>C_nominal</code> is described in <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data\">Data</a>.</p>
</html>"));
end PartialFissionProduct;
