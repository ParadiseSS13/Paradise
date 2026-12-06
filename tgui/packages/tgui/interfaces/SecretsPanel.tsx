import { useState } from 'react';
import { Button, NoticeBox, Section, Stack, Tabs } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type SecretButton = {
  id: string;
  tab: string;
  section: string;
  label: string;
  tooltip: string;
};

type SecretsPanelData = {
  tabs: string[];
  buttons: SecretButton[];
};

const groupBySection = (buttons: SecretButton[]) => {
  const sections = new Map<string, SecretButton[]>();
  for (const button of buttons) {
    const section = sections.get(button.section);
    if (section) {
      section.push(button);
    } else {
      sections.set(button.section, [button]);
    }
  }
  return [...sections.entries()];
};

export const SecretsPanel = () => {
  const { act, data } = useBackend<SecretsPanelData>();
  const { tabs, buttons } = data;
  const [currentTab, setCurrentTab] = useState(tabs[0]);
  const sections = groupBySection(buttons.filter((button) => button.tab === currentTab));

  return (
    <Window width={630} height={670}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Tabs>
              {tabs.map((tab) => (
                <Tabs.Tab key={tab} selected={tab === currentTab} onClick={() => setCurrentTab(tab)}>
                  {tab}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {sections.length === 0 ? (
                <NoticeBox>You do not have the rights to use anything in this tab.</NoticeBox>
              ) : (
                sections.map(([section, sectionButtons]) => (
                  <Section key={section} title={section}>
                    {sectionButtons.map((button) => (
                      <Button
                        key={button.id}
                        tooltip={button.tooltip}
                        tooltipPosition="top"
                        onClick={() => act('invoke', { id: button.id })}
                      >
                        {button.label}
                      </Button>
                    ))}
                  </Section>
                ))
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
