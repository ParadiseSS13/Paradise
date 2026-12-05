import { useBackend } from '../backend';
import { Window } from '../layouts';

type Alert = {
  areaName: string;
  cameraUid: string;
  category: string;
}

type Data = {
  alerts: Alert[];
  isRobot: boolean;
}

export const SiliconAlerts = (properties) => {
  const { act, data } = useBackend<Data>();
  console.log(data);

  return (
    <Window width={500} height={220}>
      <Window.Content scrollable>
        <p>TODO</p>
      </Window.Content>
    </Window>
  );
};
