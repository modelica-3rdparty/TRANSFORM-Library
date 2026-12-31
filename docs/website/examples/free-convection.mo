model HotDoor "Glass door of a fireplace that warms the air of the room"
  import TRANSFORM.HeatAndMassTransfer;
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature door(T=505);
  HeatAndMassTransfer.Resistances.Heat.ConvectionMedia_singleNode film(
    redeclare package Medium = Modelica.Media.Air.DryAirNasa,
    p=101325,
    dimension=0.71,
    surfaceArea=0.71*1.02,
    redeclare model HeatTransferCoeff =
      HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.FreeConvection (
        surface=TRANSFORM.Types.FreeConvectionSurface.Vertical));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature room(T=296);
equation
  connect(door.port, film.port_a);
  connect(film.port_b, room.port);
  annotation (experiment(StopTime=1));
end HotDoor;
