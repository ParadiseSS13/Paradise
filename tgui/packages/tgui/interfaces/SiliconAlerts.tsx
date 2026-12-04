import { useBackend } from '../backend';
import { Window } from '../layouts';

export const SiliconAlerts = (properties) => {
  const { act, data } = useBackend();
  return (
    <Window width={500} height={220}>
      <Window.Content scrollable>
        <p>TODO</p>
      </Window.Content>
    </Window>
  );
};
