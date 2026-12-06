import { Button, Section } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import { createLogger } from '../logging';

type Alert = {
  areaName: string;
  cameraName: string;
  cameraUID: string;
  category: string;
}

type Data = {
  alerts: Alert[];
  categories: string[];
  isRobot: boolean;
}

const logger = createLogger('Window');

export const SiliconAlerts = (properties) => {
  const { act, data } = useBackend<Data>();
  const { alerts, categories, isRobot } = data;

  const renderAlerts = (alerts: Alert[], category: string) => {
    if (isRobot) {
      return (
        <Section title={category}>
          {alerts.map((alert) => (
            <div key={alert.areaName}>
              {alert.areaName}
            </div>
          ))}
        </Section>
      );
    } else {
      return (
        <Section title={category}>
          {alerts.map((alert) => (
            <div key={alert.areaName}>
              {alert.areaName}
              <Button content={alert.cameraName} icon="video" onClick={() => act('camera', { cameraUID: alert.cameraUID })} />
            </div>
          ))}
        </Section>
      );
    }
  };

  return (
    <Window width={500} height={220}>
      <Window.Content scrollable>
        {categories.map((category) =>
          renderAlerts(alerts.filter((alert) => alert.category === category), category)
        )}
      </Window.Content>
    </Window>
  );
};
