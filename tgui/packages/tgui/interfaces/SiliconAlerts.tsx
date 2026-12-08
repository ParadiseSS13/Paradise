import { Box, Button, Section, Stack } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type Alert = {
  areaName: string;
  cameraName: string | null;
  cameraUID: string | null;
  category: string;
};

type Data = {
  alerts: Alert[];
  categories: string[];
  isRobot: boolean;
};

export const SiliconAlerts = (properties) => {
  const { act, data } = useBackend<Data>();
  const { alerts, categories, isRobot } = data;

  const renderAlerts = (alerts: Alert[], category: string) => {
    if (isRobot) {
      return (
        <Section title={category}>
          {alerts.length ? (
            alerts.map((alert) => <div key={alert.areaName}>{alert.areaName}</div>)
          ) : (
            <Box color="good">All Systems Nominal</Box>
          )}
        </Section>
      );
    } else {
      return (
        <Section title={category}>
          {alerts.length ? (
            alerts.map((alert) => (
              <Stack key={alert.areaName}>
                <Stack.Item>
                  {alert.areaName}
                </Stack.Item>
                <Stack.Item>
                  {alert.cameraName ? (
                    <Button
                      px="10px"
                      mx="15px"
                      content={alert.cameraName}
                      icon="video"
                      onClick={() => act('camera', { cameraUID: alert.cameraUID })}
                    />
                  ) : (
                    <Box as="span" ml="15px" color="red">
                      No Camera
                    </Box>
                  )}
                </Stack.Item>
              </Stack>
            ))
          ) : (
            <Box color="good">All Systems Nominal</Box>
          )}
        </Section>
      );
    }
  };

  return (
    <Window width={500} height={500}>
      <Window.Content scrollable>
        {categories.map((category) =>
          renderAlerts(
            alerts.filter((alert) => alert.category === category),
            category
          )
        )}
      </Window.Content>
    </Window>
  );
};
