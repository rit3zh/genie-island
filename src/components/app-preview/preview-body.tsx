import { registerComponent } from "@/utils/register-component.util";
import type { FC } from "react";
import { AtlasBody } from "./atlas-body";
import { ForecastBody } from "./forecast-body";
import type { IAppPreview } from "./interface";
import { LedgerBody } from "./ledger-body";
import { NotesBody } from "./notes-body";
import { PulseBody } from "./pulse-body";
import { TunesBody } from "./tunes-body";

const PreviewBodyBase: FC<IAppPreview> = ({ app }) => {
  switch (app.variant) {
    case "tunes":
      return <TunesBody foreground={app.foreground} />;
    case "forecast":
      return <ForecastBody foreground={app.foreground} />;
    case "notes":
      return <NotesBody foreground={app.foreground} />;
    case "pulse":
      return <PulseBody foreground={app.foreground} />;
    case "ledger":
      return <LedgerBody foreground={app.foreground} />;
    case "atlas":
      return <AtlasBody foreground={app.foreground} />;
  }
};

const PreviewBody = registerComponent("PreviewBody", PreviewBodyBase);

export { PreviewBody };
