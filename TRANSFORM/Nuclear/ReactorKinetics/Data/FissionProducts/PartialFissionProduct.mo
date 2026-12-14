within TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts;
partial record PartialFissionProduct "Base class for fission product records"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("", 0) "Names of the fission products";
  constant String[:] fissionSourceNames = fill("", 0) "Names of the fissile sources";
  constant String[:] fissionTypes = fill("", 0) "Names of the fission types, e.g., thermal and fast";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of fission products (e.g., I/Xe)";
  constant Real C_nominal[nC] = fill(1e14,nC) "Nominal amounts that scale the trace-substance inventories in fluid volumes; see the documentation of ReactorKinetics.Data";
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
        coordinateSystem(preserveAspectRatio=false)));
end PartialFissionProduct;
