import os,re
HERE=os.path.dirname(os.path.abspath(__file__))
EX=os.path.join(HERE,'..','lib','docs','examples')
OUT=os.path.join(HERE,'..','lib','docs','components.dart')
def cls(slug,i):
    s=open(f'{EX}/{slug}/{i}.dart').read(); return re.search(r'class (\w+Example)',s).group(1)
P=lambda n,t,d,df=None:(n,t,d,df)
C=[]
def comp(slug,title,desc,spec,cat,examples,props,guidance):
    C.append(dict(slug=slug,title=title,desc=desc,spec=spec,cat=cat,examples=examples,props=props,guidance=guidance))

comp('button','Button','Starts an action, like submitting a form or saving a change. Disabled when `onPressed` is null.','button','Actions',
 [('button_variants','Variants','`primary` for the main action, one per screen. `special` is Naija Red, kept for ReportGov.',200),
  ('button_sizes','Sizes','`md` is 40px tall, `sm` is 32px.',160),
  ('button_icons','With icons','Icons sit 8px from the label. Icon-only buttons need a `semanticLabel`.',160),
  ('button_full_width','Full width','For the submit button at the end of a form on a phone.',200)],
 [P('label','String','Visible text. Say exactly what happens, like "Submit application".'),
  P('onPressed','VoidCallback?','Called on tap, Enter or Space. Null disables the button.'),
  P('variant','NdsButtonVariant','primary, secondary, tertiary, outline or special.','primary'),
  P('size','NdsButtonSize','sm (32px) or md (40px).','md'),
  P('fullWidth','bool','Stretch to the available width.','false'),
  P('leadingIcon / trailingIcon','NdsIconData?','16px icon before or after the label.'),
  P('NdsButton.icon','constructor','Icon-only. Requires `icon` and `semanticLabel`.')],
 ['Use one primary button per screen, for the action most people should take.',
  'Write labels as verbs: "Continue", "Save changes". Never "OK" or "Submit" on its own.',
  'Explain why an action is unavailable instead of leaving a disabled button with no reason.'])
comp('link','Link','Moves people to another screen or page. Medium weight, underlined, in the action colour.','link','Actions',
 [('link_sizes','Sizes and states','`standalone` adds vertical padding for links on their own line.',220),
  ('link_inline','Inside a sentence','`ndsLinkSpan` puts a link inside `Text.rich`.',120)],
 [P('label','String','Link text. Make it make sense out of context.'),
  P('onPressed','VoidCallback?','Called on tap or Enter.'),
  P('size','NdsLinkSize','sm 12/16, md 14/20, lg 16/20.','md'),
  P('standalone','bool','Adds 4px or 8px of vertical padding.','false'),
  P('visited','bool','Shows the visited (muted) colour.','false'),
  P('trailingIcon','NdsIconData?','For example `NdsIcons.externalLink` for links that leave the app.'),
  P('color','Color?','Overrides every state, for links on coloured fills.')],
 ['Use a link to go somewhere and a button to do something.','Avoid "click here". Name the destination.'])
comp('text_input','Text input','A single-line field with a label, an optional hint and an error message.','text-input','Forms',
 [('text_input_default','Default','Mark the fewer of required or optional fields, not both.',320),
  ('text_input_states','Error, disabled and fixed width','Errors say what to do. A fixed `width` hints at the answer length.',340),
  ('text_input_phone','Phone','`NdsTextInputType.phone` shows the fixed +234 prefix, which is not part of the value.',140)],
 [P('label','String','Visible label and accessible name.'),
  P('type','NdsTextInputType','text, email, tel, password, number, url or phone. Sets keyboard and autofill.','text'),
  P('controller / initialValue','TextEditingController? / String?','Owns the value.'),
  P('hint','String?','Help shown under the field.'),
  P('errorText','String?','Puts the field in its error state and shows the message.'),
  P('required / optional','bool','Red asterisk, or "(optional)".','false'),
  P('enabled','bool','Disabled fields cannot be focused.','true'),
  P('prefixText','String?','Fixed text before the value, like "₦".'),
  P('width','double?','Fixed control width for short answers.'),
  P('onChanged / onSubmitted','ValueChanged<String>?','Value callbacks.')],
 ['Labels are short and sentence case. Put extra help in the hint, not the label.',
  'Never use the placeholder as the label. Only search uses a placeholder.',
  'Error messages say what to do: "Enter your NIN as 11 digits".'])
comp('textarea','Textarea','A multi-line field for messages, complaints and descriptions.','textarea','Forms',
 [('textarea_default','Default','Starts at 5 lines, grows to 12, then scrolls.',240),
  ('textarea_limit','Character limit','With `maxLength` the hint counts down as people type.',240)],
 [P('label','String','Visible label.'),P('rows','int','Starting height in lines.','5'),
  P('maxLength','int?','Character limit with a live countdown.'),P('hint / errorText','String?','As for text input.'),
  P('required / optional / enabled','bool','As for text input.')],
 ['Use a textarea when the answer may be more than one sentence.'])
comp('search_field','Search field','Site or list search with a submit button joined to the field.','search-field','Forms',
 [('search_field_default','Default, labelled and disabled','The submit button turns Naija Green while the field is focused.',280)],
 [P('onSubmitted','ValueChanged<String>','Called on the button or the keyboard search action.'),
  P('placeholder','String','Say what it searches, like "Search services".','Search website'),
  P('showLabel','bool','Show the label above, for a results page.','false'),
  P('label','String','Accessible name; visible only with `showLabel`.','Search')],
 ['Search has no error state. An empty search shows a message, not an error.'])
comp('select','Select','A single choice from a list such as state, LGA or service category.','select','Forms',
 [('select_default','Default, error and disabled','The list opens in place under the field. Arrow keys, Enter and Escape work.',380)],
 [P('label','String','Visible label.'),P('options','List<NdsOption<T>>','Value and label pairs.'),
  P('value','T?','The chosen value.'),P('onChanged','ValueChanged<T>?','Null disables the select.'),
  P('placeholder','String','Shown until something is chosen.','Select an option'),
  P('hint / errorText','String?','As for text input.')],
 ['Use radios instead when there are fewer than 6 options.','Use a combo box for long lists people know the name of.'])
comp('combo_box','Combo box','A text field with a filterable list, for long catalogues such as LGAs, countries or ministries.','combo-box','Forms',
 [('combo_box_default','Default','Type to filter. Only listed values are accepted.',320)],
 [P('options','List<NdsOption<T>>','The full list.'),P('value','T?','The chosen value, or null.'),
  P('onChanged','ValueChanged<T?>?','Null when the text is cleared.'),
  P('emptyText','String','Shown when nothing matches.','No results found'),
  P('filter','bool Function(option, query)?','Custom matching. Defaults to a case-insensitive "contains".')],
 ['The list scrolls after six options, with a visible scrollbar on desktop.'])
comp('checkbox','Checkbox','Lets people pick one or more answers from a list, or confirm something in a single box.','checkbox','Forms',
 [('checkbox_group','Group','`NdsCheckboxGroup` handles the legend, hint and the set of values.',260),
  ('checkbox_single','Single confirmation','Errors appear above the options with an icon.',160)],
 [P('label','String','The option. The whole label is clickable.'),P('value','bool','Ticked or not.'),
  P('onChanged','ValueChanged<bool>?','Null disables it.'),P('hasError','bool','Red border.','false'),
  P('NdsCheckboxGroup','widget','`legend`, `options`, `values` (a Set), `onChanged`, `hint`, `errorText`.')],
 ['Explain why an option is unavailable instead of only disabling it.'])
comp('radio','Radio','Lets people choose exactly one answer from a short list.','radio','Forms',
 [('radio_group','Group','Options sit 12px apart.',240),('radio_inline','Inline','For two short answers like Yes and No.',140)],
 [P('NdsRadioGroup<T>','widget','`legend`, `options`, `value`, `onChanged`, `hint`, `errorText`, `direction`.'),
  P('NdsRadio<T>','widget','`label`, `value`, `groupValue`, `onChanged`, `hasError`.')],
 ['Use radios for up to about 6 options; use a select beyond that.','Order options logically, not alphabetically, unless the list is long.'])
comp('toggle','Toggle','Changes a setting straight away, like turning on email updates.','toggle','Forms',
 [('toggle_default','Default','Shows "On" or "Off" beside the switch, so colour is never the only cue.',260)],
 [P('label','String','The setting. Also the switch\'s accessible name.'),P('value','bool','On or off.'),
  P('onChanged','ValueChanged<bool>?','Null disables it.'),P('hint','String?','What happens when the setting is on.'),
  P('onText / offText','String','Status words.','On / Off')],
 ['Use a toggle only for changes that apply immediately. In a form with a submit button, use a checkbox.'])
comp('input_group','Input group','Related fields under one question in a fieldset, such as first, middle and last name.','input-group','Forms',
 [('input_group_name','Name','The legend asks the question; each field marks itself as required or optional.',380)],
 [P('legend','String','The question. No asterisk on the legend.'),P('fields','List<Widget>','Usually `NdsTextInput`s.'),
  P('direction','Axis','vertical, or horizontal for short related parts.','vertical'),P('hint','String?','Help under the legend.')],
 ['Keep names stacked on every screen size.'])
comp('date_input','Date input','Lets people enter a date by typing day, month and year.','date-input','Forms',
 [('date_input_default','Typed date','Press Continue with an impossible date, like 31 2 2000, to see the error.',260)],
 [P('legend','String','The question.'),P('hint','String?','An example date in the format you expect.'),
  P('errorText','String?','One message for the whole date; every part turns red.'),
  P('onChanged','ValueChanged<NdsDateParts>?','`parts.date` is null until all three make a real date.'),
  P('initialValue','DateTime?','Pre-fills the parts.')],
 ['Use typed boxes for dates people know, like a date of birth.'])
comp('file_upload','File upload','Lets people attach a file from their device.','file-upload','Forms',
 [('file_upload_default','Single file','The package draws the field; picking is up to your app.',200)],
 [P('label','String','Says what to upload.'),P('files','List<NdsUploadedFile>','Name and details of chosen files.'),
  P('onChoose','VoidCallback?','Open your picker here (file_selector, image_picker). Null disables.'),
  P('onRemove','ValueChanged<NdsUploadedFile>?','Shows a remove button per file.'),
  P('multiple','bool','Lists several files.','false'),P('hint','String?','File types and size limit.')],
 ['Say which file types and the size limit in the hint.'])
comp('error_summary','Error summary','Lists every error after a submit fails, each linking to its field.','error-summary','Forms',
 [('error_summary_form','In a form','Submit with empty fields. Focus moves to the summary; each link focuses its field.',420)],
 [P('errors','List<NdsErrorItem>','Text and an `onTap` that focuses the field, in field order.'),
  P('title','String','Keep the default.','There is a problem'),
  P('focusNode','FocusNode?','Request focus after submit so screen readers announce it.')],
 ['Show it at the top of the form, and repeat each message on its field.'])
comp('alert','Alert','A message about the screen or form people are on.','alert','Feedback',
 [('alert_statuses','Statuses','Info, success, warning and error, each with an 8px strip.',420),
  ('alert_reference','With a reference','For the confirmation at the end of a service.',260)],
 [P('status','NdsStatus','info, success, warning or error.','info'),P('layout','NdsAlertLayout','standard or compact (8px padding).','standard'),
  P('title / message','String?','A short summary, then one or two sentences on what to do next.'),
  P('reference','String?','A reference number, shown large.'),P('links','List<NdsAlertLink>','Links listed under the message.'),
  P('action','Widget?','A button or link at the end.')],
 ['Error and warning alerts are announced as live regions.','Do not rely on colour: the title and message carry the meaning.'])
comp('badge','Badge','A compact label for status, category or count.','badge','Feedback',
 [('badge_variants','Variants','Use the same variant for the same status everywhere.',120),
  ('badge_types','Icon, numeric and dismissible','Dismissible badges remove a filter.',120)],
 [P('label','String','One or two words, sentence case.'),P('variant','NdsBadgeVariant','neutral, info, success, warning or error.','neutral'),
  P('icon','NdsIconData?','Leading icon on standard badges.'),
  P('NdsBadge.numeric','constructor','`count` and `countLabel` (what it counts, for screen readers).'),
  P('NdsBadge.dismissible','constructor','`onRemove` and `removeLabel`, like "Remove Lagos filter".')],
 [])
comp('banner','Banner','A full-width bar for site-wide announcements, or to mark an official government service.','banner','Feedback',
 [('banner_types','Official and site-wide','The official banner uses the shield in Naija Green.',220)],
 [P('NdsBanner.official','constructor','`officialText`, `knowText`, `onKnow`.'),
  P('NdsBanner.siteWide','constructor','`message` (90 characters at most on mobile), `linkText`, `onLink`, `onDismiss`.')],
 ['Put the official banner at the very top of every screen of a government service.'])
comp('toast','Toast','A short, temporary message that confirms an action or reports a change.','toast','Feedback',
 [('toast_trigger','Showing a toast','`NdsToast.show` uses the host that `NdsApp` adds.',140),
  ('toast_static','States','Errors use a red disc with an exclamation.',360)],
 [P('NdsToast.show','static','`context`, `status`, `title`, `message`, `duration` (5 seconds).'),
  P('status','NdsStatus','Sets the icon and colour.','info'),P('title','String?','A few words. Leave it out for one line.'),
  P('message','String','One or two sentences.')],
 ['Never put the only copy of important information in a toast: it disappears.'])
comp('modal','Modal','A panel over a dimmed screen for one focused task: a decision people must make, or a notice they must see.','modal','Feedback',
 [('modal_dialog','Dialog','`showNdsModal` returns whatever the modal pops with.',140),
  ('modal_alert','Alert, and the panel inline','The panel can also sit inline, as on the right.',320)],
 [P('type','NdsModalType','dialog (decision) or alert (notice).','dialog'),P('title','String?','Names the modal.'),
  P('semanticLabel','String?','Names it when there is no visible title.'),P('message / content','String? / Widget?','Body.'),
  P('confirmLabel','String','The main action, like "Submit". Never "OK".','Agree'),
  P('cancelLabel / showCancel','String / bool','Secondary action on dialogs.','Disagree / true'),
  P('onConfirm / onCancel / onClose','VoidCallback?','Actions.')],
 ['Use a modal only when people must deal with something before going on.'])
comp('breadcrumb','Breadcrumb','Shows where a screen sits, so people can go back up a level.','breadcrumb','Navigation',
 [('breadcrumb_default','Trail, collapsed and parent','Trails over four steps collapse; tap the ellipsis to expand. On phones the default shows one ‹ Parent link.',220)],
 [P('items','List<NdsCrumb>','From Home to the parent, in order.'),P('current','String','The screen people are on. Not a link.'),
  P('mobile','NdsBreadcrumbMobile','parent or trail on small screens.','parent'),P('collapse','bool','Collapse long trails.','true')],
 [])
comp('pagination','Pagination','Moves through a long list split into pages.','pagination','Navigation',
 [('pagination_numbered','Numbered','The current page is filled. Labels hide on phones.',120),
  ('pagination_prev_next','Previous and next','"Page 1 of 4" between the links.',120)],
 [P('currentPage','int','From 1 to `totalPages`.'),P('totalPages','int','Hide pagination when there is one page.'),
  P('onPageChanged','ValueChanged<int>','Called with the new page.'),P('type','NdsPaginationType','numbered or prevNext.','numbered')],
 [])
comp('tabs','Tabs','Splits related content on one screen into panels people switch between.','tabs','Navigation',
 [('tabs_default','Default','The 4px bar, not the colour, shows the open tab. Arrow keys move between tabs.',240)],
 [P('tabs','List<NdsTab>','2 to 5 tabs, each a `label` and `content`.'),P('initialIndex / index','int','Uncontrolled or controlled selection.','0'),
  P('onChanged','ValueChanged<int>?','Called when a tab opens.'),P('semanticLabel','String?','Says what the tabs are about.')],
 ['Each panel starts with a heading repeating its label.'])
comp('stepper','Stepper','Shows how many steps a task has, where someone is, and what is left.','stepper','Navigation',
 [('stepper_layouts','Inline, stacked and compact','Use compact for progress on phones.',420),
  ('stepper_vertical','Explainer','Leave `currentStep` null to explain a process ("How it works").',380)],
 [P('steps','List<NdsStep>','Three to five steps; `description` shows in stacked and vertical.'),
  P('currentStep','int?','Zero-based. Earlier steps show as done.'),
  P('layout','NdsStepperLayout','inline, stacked, vertical or compact.','inline'),P('semanticLabel','String','Like "Progress" or "How it works".','Progress')],
 [])
comp('accordion','Accordion','Headers that each open and close a panel of related content.','accordion','Content',
 [('accordion_group','Group','Panels open and close independently.',300)],
 [P('title','String','Says what is inside, as a question or short phrase.'),P('content / child','String? / Widget?','The panel.'),
  P('initiallyOpen','bool','Start open.','false'),P('open / onChanged','bool? / ValueChanged<bool>?','Controlled mode.')],
 ['Do not hide information most people need. Keep panels short and link out for long content.'])
comp('card','Card','One self-contained item, such as a news story, a service or a report.','card','Content',
 [('card_default','Clickable and static','Clickable cards are one link named by the title. Static cards may carry actions.',260),
  ('card_media','With media','Side-by-side from 640px; full-bleed for grids.',560)],
 [P('title / body / caption','String?','Caption is one line, like the date.'),P('onPressed','VoidCallback?','Makes the whole card a link.'),
  P('media','Widget?','Cropped to `mediaAspectRatio` (default 4:3).'),P('horizontal','bool','Media at the side on wide layouts.','false'),
  P('size','NdsCardSize','small or large.','small'),P('padding','NdsCardPadding','padded or fullBleed.','padded'),
  P('actions','List<Widget>','Static cards only: one link, or one or two buttons.')],
 [])
comp('key_figures','Key figures','A row of numbers with short labels that shows results at a glance.','key-figures','Content',
 [('key_figures_default','Default','Numbers count up once; reduced motion shows them at once.',260)],
 [P('figures','List<NdsKeyFigure>','Value and label pairs.'),P('source','String?','Where the figures come from, and the date.'),
  P('alignStart','bool','Left-aligned, for cards.','false'),P('divider','bool','Lines between figures.','true'),P('countUp','bool','Animate numbers.','true')],
 [])
comp('data_table','Data table','Rows and columns people read and compare, like published figures or office details.','data-table','Content',
 [('data_table_sortable','Sortable','Sortable headers are buttons. Narrow screens scroll sideways.',360)],
 [P('caption','String','Says what the table shows, and when.'),P('columns','List<NdsTableColumn<T>>','Label, `cell`, optional `sortKey`, `numeric`, `flex`.'),
  P('rows','List<T>','Your data.'),P('initialSortColumn','int?','Start sorted on a useful column.')],
 ['Right-align numbers and use tabular figures so digits line up.'])

# Site chrome, added from the NDS header, footer, lockup, language-switcher,
# cookie-banner, contact-block, video-embed specs; form field has no spec file.
comp('form_field','Form field','The parts around every question: a label, an optional hint, an error message after a failed submit, and a legend for groups.',None,'Forms',
 [('form_field_parts','Label, hint and error','Every field component builds these parts. The error takes the hint\'s place, below the control.',360),
  ('form_field_custom','Your own control, and a legend','`NdsFieldLayout` puts the parts around any control. Groups ask their question in a legend.',420)],
 [P('NdsFieldLayout','widget','`label`, `hint`, `error`, `required`, `optional`, `enabled` around a `control`.'),
  P('NdsFieldLabel','widget','The label, with a red asterisk for `required` or "(optional)".'),
  P('NdsFieldHint','widget','Help most people need: a format, where to find a number, or why we ask.'),
  P('NdsFieldError','widget','What went wrong and how to fix it, shown only after a submit fails.')],
 ['Give every field a visible label. Never use placeholder text instead.',
  'Add a hint only when most people need help.',
  'Show errors only after people have answered and submitted.',
  'Use a legend for a group of fields, not for a single field: its label does that.'])
comp('cookie_banner','Cookie banner','Asks people to accept or reject non-essential cookies before anything is stored.','cookie-banner','Feedback',
 [('cookie_banner_default','Default','Accept is a secondary button and Reject a tertiary one, so neither is pushed.',260),
  ('cookie_banner_layer','Pinned to the screen','`NdsCookieBannerLayer` pins it 16px from the bottom corner, full width on phones.',420)],
 [P('onAccept / onReject','VoidCallback','Store the choice, then hide the banner.'),
  P('onPrivacy','VoidCallback','Opens the privacy policy.'),
  P('title','String','One line.','We use cookies to improve this website'),
  P('messageLead / privacyLinkText / messageTail','String','The message around the privacy link.'),
  P('acceptLabel / rejectLabel','String','Button labels.','Accept / Reject'),
  P('NdsCookieBannerLayer','widget','`child`, `banner` (null once people choose) and `placement`: bottomRight or bottomLeft.')],
 ['Store nothing optional until people accept.',
  'Make rejecting as easy as accepting.',
  'Let people change their mind with a Cookie settings link in the footer.'])
comp('language_switcher','Language switcher','Lets people move to another language version. The trigger shows the current language; the menu lists every language on offer.','language-switcher','Navigation',
 [('language_switcher_default','Default','The menu opens 4px under the trigger, right edges aligned. Escape closes it.',260)],
 [P('languages','List<NdsLanguage>','`code` (BCP 47) and `name`, written in that language.'),
  P('current','String','The code of the language on screen.'),
  P('onChanged','ValueChanged<NdsLanguage>?','Null disables the switcher.'),
  P('menuHeader','String?','Optional header above the list.'),
  P('mobile','bool?','44px trigger for touch. Null follows the screen size.')],
 ['Name each language in its own language: Hausa, Igbo, Yorùbá.',
  'List English first, then the rest in alphabetical order of their own names.',
  'Put it at the end of the header\'s navigation row with `NdsHeader.tools`.'])
comp('contact_block','Contact block','The organisation\'s email, phone, address and opening hours in one block, for a contact page or a footer.','contact-block','Content',
 [('contact_block_full','Full','Row labels and large links. Several offices list one entry per region.',420),
  ('contact_block_compact','Compact','Labels for screen readers only, smaller text and medium links, for sidebars.',220)],
 [P('items','List<NdsContactItem>','Use `.email`, `.phone`, `.address` and `.hours`, or the main constructor with an icon.'),
  P('heading','String?','Use the right level for the page. Null leaves it out.','Contact us'),
  P('type','NdsContactBlockType','full or compact.','full')],
 ['Give general enquiries, not a named person\'s details.',
  'Make phone numbers and email addresses actions that open the dialler or mail app.'])
comp('video_embed','Video embed','A 16:9 video with a title and an optional one-line description.','video-embed','Content',
 [('video_embed_default','Default','Only the poster loads with the screen. Press play to swap in the player.',420)],
 [P('title','String','Names the video and the player.'),
  P('description','String?','One line on what the video shows.'),
  P('poster / onPlay','Widget? / VoidCallback?','The poster with a play button over it.'),
  P('player','Widget?','Your player, such as `package:video_player`, with captions.'),
  P('onTranscript','VoidCallback?','Shows a transcript link, for videos with speech.')],
 ['Caption speech, and offer a transcript.',
  'Don\'t autoplay.'])
comp('lockup','Lockup','The coat of arms or the organisation\'s logo with its name, linking home. It sits at the left of the header.','lockup','Layout',
 [('lockup_types','Types','The type comes from the site\'s setup. These use stand-ins: pass the approved artwork.',520),
  ('lockup_mobile','Mobile','Smaller marks, and the name wraps within 249px.',120)],
 [P('type','NdsLockupType','ministry, agency, logoWithName, sealName or governmentService.'),
  P('name','String','The full official name. Leave "Federal Ministry of" out for ministries.'),
  P('coatOfArms / logo / seal','Widget?','The approved artwork, such as `Image.asset`. The package ships none.'),
  P('onPressed','VoidCallback?','Goes to the home page.'),
  P('prefix','String','Shown above ministry names.','Federal Ministry of'),
  P('mobile','bool?','Mobile sizes. Null follows the screen size.')],
 ['Use the approved coat of arms only, never redrawn or recoloured. See Foundations, Coat of arms.',
  'The arms and seal are decorative here: the name beside them is read out.'])
comp('header','Header','The site masthead: lockup, optional search, primary navigation, an optional ReportGov button and the Naija Green brand rule.','header','Layout',
 [('header_desktop','Desktop','Sections with links open a submenu: a list, or rich links with descriptions.',300),
  ('header_mobile','Mobile','Menu opens the navigation under the header; sections drill down to their links.',300),
  ('header_loading','Loading','Grey placeholders while the identity and menu load.',220)],
 [P('lockup','Widget','Usually an `NdsLockup`.'),
  P('navigation','List<NdsNavItem>','`label`, `onPressed` or `links`, `current`, `subMenuType`, `subMenuHeading`.'),
  P('onSearch','ValueChanged<String>?','Shows search: a field on desktop, a button on phones.'),
  P('onReportGov','VoidCallback?','Shows the red ReportGov button.'),
  P('tools','List<Widget>','Extra controls, such as `NdsLanguageSwitcher`.'),
  P('device','NdsDevice?','Desktop or mobile layout. Null uses mobile on phones.'),
  P('mobileMenu','NdsHeaderMobileMenu','drillDown or dropdown.','drillDown'),
  P('loading','bool','Shows placeholders.','false')],
 ['Use one header on every screen, under the official banner.',
  'Keep top-level sections to about five or six, with short labels.',
  'Mark the section people are in with `current`.'])
comp('footer','Footer','The last thing on every screen: who runs the service, where to find contact details, policies and the main sections.','footer','Layout',
 [('footer_columns','Columns','Identity and social, link groups with contact details, then the legal row.',640),
  ('footer_split','Split','For agencies: identity, parent ministry, contact and social beside the link groups.',640),
  ('footer_compact','Compact','Identity, social and the legal row only.',360),
  ('footer_two_tone','Two-tone','Contact and links on a light band; identity and legal on a darker band.',640)],
 [P('layout','NdsFooterLayout','columns, split, compact or twoTone. One layout per site.','columns'),
  P('name / prefix / logo / onHome','String / String? / Widget? / VoidCallback?','The identity.'),
  P('parentName / onParent','String? / VoidCallback?','An agency\'s parent ministry, in split.'),
  P('groups','List<NdsFooterGroup>','Up to four groups of up to six links.'),
  P('contact','NdsFooterContact?','General enquiries: email, phone and address.'),
  P('social','List<NdsSocialLink>','Official accounts only.'),
  P('legal','List<NdsFooterLink>','Privacy policy, cookie settings, accessibility statement, terms of use, freedom of information.'),
  P('copyright','String','One line, like "© 2026 Organisation name". No "All rights reserved".'),
  P('maxWidth','double?','Caps the content width. Null uses the full width.')],
 ['Always include the legal links and the copyright line.',
  'Link only to the organisation\'s own social accounts.'])
comp('faq','FAQ','Common questions and short answers, optionally grouped by topic tabs.','faq','Patterns',
 [('faq_tabs','With topic tabs','Each topic is a tab; each question is an accordion.',480),
  ('faq_list','Without tabs','For a short list on one topic.',300)],
 [P('title','String','The section heading.','Frequently asked questions'),
  P('body','String?','A short intro under the heading.'),
  P('topics','List<NdsFaqTopic>','Topic tabs, each with its questions.'),
  P('items','List<NdsFaqItem>','Questions without tabs. Each has a `question` and an `answer` or `child`.')],
 ['Write questions the way people ask them.',
  'Keep answers short, and link to the full guidance.',
  'Use tabs only when there are enough questions to need topics.'])
comp('meet_the_leadership','Meet the leadership','Introduces an organisation\'s leaders: a short preview on the home page, or everyone with a search in About.','meet-the-leadership','Patterns',
 [('leadership_preview','Preview','Up to four people and a View all button.',480),
  ('leadership_all','View all','Everyone, with a search by name or role. Try a name that isn\'t there.',640)],
 [P('title','String','The section heading.'),
  P('people','List<NdsPersonCard>','In protocol order. Each has `name`, `role`, `photo`, `badgeLabel` and `onPressed`.'),
  P('view','NdsLeadershipView','preview or all.','preview'),
  P('lead','String?','One sentence of about 80 characters.'),
  P('onViewAll','VoidCallback?','Opens the full list, in the preview.')],
 ['List people in protocol order, never alphabetically.',
  'Use square head-and-shoulders photos.',
  'Write roles in plain words.'])
comp('office_location','Office location','The written address beside a map, with a directions link. The map supports the address; it never replaces it.','map-embed','Patterns',
 [('office_location_default','Default','Details on the left on wide screens; the map comes first on phones.',480),
  ('office_location_states','Static, loading and unavailable','When the map can\'t load, the frame points people to the address and the link.',1200)],
 [P('NdsOfficeLocation','widget','`contact` (usually `NdsContactBlock`) and `map` (usually `NdsMapEmbed`).'),
  P('NdsMapEmbed.title','String','Names the place, like "Map showing the ministry, Abuja".'),
  P('NdsMapEmbed.state','NdsMapEmbedState','interactive, static, loading or unavailable.','interactive'),
  P('NdsMapEmbed.map','Widget?','Your map widget or image, with one marker centred on the office.'),
  P('NdsMapEmbed.onDirections','VoidCallback?','Opens directions in a maps app.')],
 ['Always show the written address.',
  'Show the unavailable state when map cookies are declined.'])

# design.gov.ng paths that differ from the slug.
SITE_SLUGS={'cookie_banner':'cookie'}
def design_url(c):
    section='patterns' if c['cat']=='Patterns' else 'components'
    return f"https://www.design.gov.ng/{section}/{SITE_SLUGS.get(c['slug'], c['slug'].replace('_','-'))}/"
for c in C: c['url']=design_url(c)

L=["// GENERATED by tool/gen_docs.py. Edit the generator, not this file.","","import 'package:example/docs/docs.dart';"]
for c in C:
    for e in c['examples']:
        L.append(f"import 'package:example/docs/examples/{c['slug']}/{e[0]}.dart';")
L.append("")
def q(s): return "'"+s.replace("\\","\\\\").replace("'","\\'").replace('$','\\$')+"'"
cats=[]
for c in C:
    if c['cat'] not in cats: cats.append(c['cat'])
    var=re.sub(r'_(\w)',lambda m:m.group(1).upper(),c['slug'])+'Doc'
    c['var']=var
    L.append(f"final {var} = ComponentDoc(")
    L.append(f"  slug: {q(c['slug'])},")
    L.append(f"  title: {q(c['title'])},")
    if c['spec']: L.append(f"  specName: {q(c['spec'])},")
    L.append(f"  designUrl: {q(c['url'])},")
    L.append(f"  description: {q(c['desc'])},")
    L.append("  examples: [")
    for i,t,d,h in c['examples']:
        L.append("    ComponentExample(")
        L.append(f"      id: {q(i)},")
        L.append(f"      title: {q(t)},")
        L.append(f"      description: {q(d)},")
        L.append(f"      minPreviewHeight: {h},")
        L.append(f"      builder: (_) => const {cls(c['slug'],i)}(),")
        L.append("    ),")
    L.append("  ],")
    if c['props']:
        L.append("  props: [")
        for n,t,d,df in c['props']:
            L.append(f"    PropDoc({q(n)}, {q(t)}, {q(d)}"+(f", defaultValue: {q(df)}" if df else "")+"),")
        L.append("  ],")
    if c['guidance']:
        L.append("  guidance: [")
        for g in c['guidance']: L.append(f"    {q(g)},")
        L.append("  ],")
    L.append(");")
    L.append("")
L.append("final List<DocGroup> componentGroups = [")
for cat in cats:
    L.append(f"  DocGroup(title: {q(cat)}, pages: [")
    for c in C:
        if c['cat']==cat: L.append(f"    {c['var']},")
    L.append("  ]),")
L.append("];")
open(OUT,'w').write("\n".join(L)+"\n")
dirs=sorted({c['slug'] for c in C})
print('pubspec asset folders:'); print("\n".join(f"    - lib/docs/examples/{d}/" for d in dirs))
print(len(C), cats)

ROOT=os.path.join(HERE,'..','..')
SKILL=os.path.join(ROOT,'skills','nds-flutter','components')
files={}
for c in C:
    out=[f"# {c['title']}",'',c['desc'],'',(f"NDS spec: `{c['spec']}`. " if c['spec'] else '')+f"Category: {c['cat']}.",'',f"Design guidance: {c['url']}",'']
    if c['guidance']:
        out+=['## Guidance','']+[f"- {g}" for g in c['guidance']]+['']
    if c['props']:
        out+=['## Properties','','| Name | Type | Default | Description |','| --- | --- | --- | --- |']
        for n,t,d,df in c['props']:
            out.append(f"| `{n}` | `{t}` | {df or '–'} | {d} |")
        out.append('')
    for i,t,d,h in c['examples']:
        src=open(os.path.join(EX,c['slug'],i+'.dart')).read().rstrip()
        out+=[f"## {t}",'',d,'','```dart',src,'```','']
    files[os.path.join(SKILL,c['slug'].replace('_','-')+'.md')]='\n'.join(out).rstrip()+'\n'
import sys
check='--check' in sys.argv
stale=[]
existing=set(os.path.join(SKILL,f) for f in os.listdir(SKILL)) if os.path.isdir(SKILL) else set()
for path,content in files.items():
    if os.path.exists(path) and open(path).read()==content: continue
    stale.append(path)
    if not check:
        os.makedirs(SKILL,exist_ok=True); open(path,'w').write(content)
for path in existing-set(files):
    stale.append(path)
    if not check: os.remove(path)
if check and stale:
    print('Stale skill files:'); print('\n'.join(stale)); sys.exit(1)
print(f'skills: {len(files)} component files, {len(stale)} changed')
