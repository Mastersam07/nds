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
 ['Use a button to do something: submit, save, continue or open a dialog. Use a link to go to another screen.',
  'Use one primary button per screen, for the action most people should take.',
  'Write labels as verbs that say what happens: "Continue", "Save changes". Never "OK" or "Submit" on its own.',
  'Put the primary action last. On phones, stack buttons full width with the primary on top, 12px apart.',
  "Don't put two primary buttons side by side, or a ReportGov button next to a submit button.",
  'Prefer an enabled button that shows errors on submit to a disabled one. If an action is unavailable, say why.',
  'Use icon-only buttons only when the icon is unmistakable, and always give them a `semanticLabel`.'])
comp('link','Link','Moves people to another screen or page. Medium weight, underlined, in the action colour.','link','Actions',
 [('link_sizes','Sizes and states','`standalone` adds vertical padding for links on their own line. A link that leaves the app says so in its text.',220),
  ('link_inline','Inside a sentence','`ndsLinkSpan` puts a link inside `Text.rich`.',120)],
 [P('label','String','Link text. Make it make sense out of context, and add "(opens in a new tab)" when it leaves the app.'),
  P('onPressed','VoidCallback?','Called on tap or Enter.'),
  P('size','NdsLinkSize','sm 12/16, md 14/20, lg 16/20.','md'),
  P('standalone','bool','Adds 4px or 8px of vertical padding.','false'),
  P('visited','bool','Shows the visited (muted) colour.','false'),
  P('trailingIcon','NdsIconData?','NDS links have no icons, so leave this out. If an action needs an icon, use a tertiary button.'),
  P('color','Color?','Overrides every state, for links on coloured fills.'),
  P('ndsLinkSpan','function',"A link inside `Text.rich`. It can't take keyboard focus: use `NdsLink`, or a `WidgetSpan` holding one, when keyboard access matters.")],
 ['Use a link to go somewhere and a button to do something.',
  'Make link text say where it goes. Avoid "click here", "read more" and bare URLs.',
  'When a link leaves the app or opens a new tab, say so in the text: "(opens in a new tab)".',
  "Don't add icons to links. If an action needs an icon, use a tertiary button.",
  'Keep the underline in every state, so links never rely on colour alone.',
  "Don't put two links side by side without space or a separator.",
  'Write link text in sentence case.'])
comp('text_input','Text input','A single-line field with a label, an optional hint and an error message.','text-input','Forms',
 [('text_input_default','Default','Labels are short noun phrases. Required fields show an asterisk; optional ones say "(optional)".',320),
  ('text_input_states','Error, disabled and fixed width','Errors say what to do. A fixed `width` hints at the answer length.',340),
  ('text_input_phone','Phone','`NdsTextInputType.phone` shows the fixed +234 prefix, which is not part of the value. The example number goes in the hint.',140)],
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
 ['Use a text input for short, one-line answers: email addresses, phone numbers, reference numbers.',
  'Give every field a short, visible label in sentence case. Don\'t start it with "Please enter".',
  'Never use a placeholder as the label or to show an example. Only search uses a placeholder.',
  'Ask for names in parts (first, middle, last) with an input group, never in one "Full name" box.',
  'Size the field to the answer with `width`, like a NIN or postcode. Set `type` and `autofillHints` too.',
  'Add a hint only when people need help, like a format or where to find a number.',
  'Error messages say how to fix the problem: "Enter your NIN as 11 digits", not "Invalid input".'])
comp('textarea','Textarea','A multi-line field for messages, complaints and descriptions.','textarea','Forms',
 [('textarea_default','Default','Starts at 5 lines, grows to 12, then scrolls.',240),
  ('textarea_limit','Character limit','With `maxLength` the hint counts the characters remaining, then how many are too many.',240)],
 [P('label','String','Visible label.'),P('rows','int','Starting height in lines.','5'),
  P('maxLength','int?','Character limit. Shows "N characters remaining", then "N characters too many". Typing is never cut off.'),
  P('hint / errorText','String?','As for text input.'),
  P('required / optional / enabled','bool','As for text input.'),
  P('behaviour','–','Over the limit the field shows an error and the count; the count is announced once typing pauses.')],
 ['Use a textarea when the answer may be more than one line. Use a text input for short answers.',
  'Say the limit in the hint before people type: "You can enter up to 500 characters".',
  'Label it with what to write, like "Your message".',
  'Use the hint to say what to leave out, such as NIN, BVN or bank details.',
  'Error messages say how to fix it, like "Enter your message", and keep what people wrote.',
  "Don't use a large textarea for a short answer: it invites long replies."])
comp('search_field','Search field','Site or list search with a submit button joined to the field.','search-field','Forms',
 [('search_field_default','Default and labelled','The submit button turns Naija Green while the field is focused.',220)],
 [P('onSubmitted','ValueChanged<String>','Called on the button or the keyboard search action.'),
  P('placeholder','String','Say what it searches, like "Search services".','Search website'),
  P('showLabel','bool','Show the label above, for a results page.','false'),
  P('label','String','Accessible name; visible only with `showLabel`.','Search'),
  P('keyboard','–','Escape clears the field.')],
 ['Use it for site search in the header, or to search long lists like services and publications.',
  'Say what it searches in the placeholder: "Search services", not "Search…".',
  'On a results page, show the label and say what was searched: "12 results for \'passport\'".',
  'When nothing matches, suggest checking the spelling and link to the full list.',
  "Hide search when it isn't available. Don't show it disabled.",
  'Search has no error state. An empty search shows a message, not an error.',
  "Don't use it to filter a short list or to ask a form question."])
comp('select','Select','A single choice from a list such as state, LGA or service category.','select','Forms',
 [('select_default','Default, error and disabled','The list opens in place under the field. Arrow keys, Enter and Escape work.',380)],
 [P('label','String','Visible label.'),P('options','List<NdsOption<T>>','Value and label pairs.'),
  P('value','T?','The chosen value.'),P('onChanged','ValueChanged<T>?','Null disables the select.'),
  P('placeholder','String','Shown until something is chosen, like "Select a state".','Select an option'),
  P('hint / errorText','String?','As for text input.'),
  P('keyboard','–','Type a letter to jump to the first option that starts with it.')],
 ['Use a select for about 7 to 15 options people can scan, like a state or service category.',
  'Use radios for fewer than 7 options or a yes/no question, and a combo box for more than 15.',
  'Use plain labels like "State" or "Local government area".',
  'Make the placeholder say what to choose: "Select a state".',
  'Order states and LGAs alphabetically. Put common options first only with evidence.',
  'Error messages say what to do, like "Select your state", not "Invalid selection".'])
comp('combo_box','Combo box','A text field with a filterable list, for long catalogues such as LGAs, countries or ministries.','combo-box','Forms',
 [('combo_box_default','Default','Type to filter. Only listed values are accepted.',320)],
 [P('options','List<NdsOption<T>>','The full list.'),P('value','T?','The chosen value, or null.'),
  P('onChanged','ValueChanged<T?>?','Null when the text is cleared.'),
  P('emptyText','String','Shown when nothing matches. Say what to try next.','No results found'),
  P('filter','bool Function(option, query)?','Custom matching. Defaults to a case-insensitive "contains".'),
  P('optional / focusNode','bool / FocusNode?','As on select.'),
  P('emptyTextBuilder','String Function(String query)?','Builds the no-match message from the query, like "No LGA matches \'lkj\'".'),
  P('behaviour','–','The number of matches is announced politely. Typed text stays in the field on blur.')],
 ['Use a combo box for lists of more than about 15 options people know the answer to, like LGAs or countries.',
  'Use a select for 7 to 15 options, and radios for fewer than 7.',
  'Write the label in full: "Local government area (LGA)", not "LGA".',
  'Add a hint such as "Start typing, then choose from the list".',
  'Keep matches in the same order as the full list.',
  'Make no-match and error text say how to recover: "No LGA matches \'lkj\'. Check the spelling."',
  'The list scrolls after six options, with a visible scrollbar on desktop.'])
comp('checkbox','Checkbox','Lets people pick one or more answers from a list, or confirm something in a single box.','checkbox','Forms',
 [('checkbox_group','Group','`NdsCheckboxGroup` handles the legend, hint and the set of values.',260),
  ('checkbox_single','Single confirmation','Errors appear above the options with an icon.',160)],
 [P('label','String','The option. The whole label is clickable.'),P('value','bool','Ticked or not.'),
  P('onChanged','ValueChanged<bool>?','Null disables it.'),P('hasError','bool','Red border.','false'),
  P('NdsCheckboxGroup','widget','`legend`, `options`, `values` (a Set), `onChanged`, `hint`, `errorText`.')],
 ['Use checkboxes when people can pick several answers, or to confirm one thing, like agreeing to terms.',
  'Use radios for exactly one answer, and a toggle for a setting that applies straight away.',
  'Ask the question in the legend, with "Select all that apply" as the hint.',
  'Keep options short and positive: "Send me updates", not "Don\'t send me updates".',
  'Stack options one per line on every screen size, never in columns.',
  'Show one error for the group that says what to do: "Select how you want to be contacted".',
  'Explain why an option is unavailable instead of only disabling it.'])
comp('radio','Radio','Lets people choose exactly one answer from a short list.','radio','Forms',
 [('radio_group','Group','Options are stacked, 12px apart.',240)],
 [P('NdsRadioGroup<T>','widget','`legend`, `options`, `value`, `onChanged`, `hint`, `errorText`.'),
  P('direction','Axis','On `NdsRadioGroup`. NDS stacks options vertically and never in columns, so keep the default.','vertical'),
  P('NdsRadio<T>','widget','`label`, `value`, `groupValue`, `onChanged`, `hasError`.'),
  P('keyboard','–','The group is one Tab stop. Arrow keys move to the next option and select it.')],
 ['Use radios when there is exactly one answer and fewer than 7 options, or for a yes/no question.',
  'Use checkboxes when more than one answer is allowed, and a select for 7 or more options.',
  'Stack options vertically, one per line, never in columns.',
  'Ask the question in the legend and keep options short: "Yes" and "No", not sentences.',
  'Put the most common option first. Add "None of these" or "Prefer not to say" when they apply.',
  "Don't preselect an option, so people make a real choice.",
  'Show one error for the group that says what to do: "Select if you have changed your name".'])
comp('toggle','Toggle','Changes a setting straight away, like turning on email updates.','toggle','Forms',
 [('toggle_default','Default','Shows "On" or "Off" beside the switch, so colour is never the only cue.',260)],
 [P('label','String','The setting. Also the switch\'s accessible name.'),P('value','bool','On or off.'),
  P('onChanged','ValueChanged<bool>?','Null disables it.'),P('hint','String?','What happens when the setting is on.'),
  P('onText / offText','String','Status words.','On / Off')],
 ['Use a toggle only for changes that apply immediately. In a form with a submit button, use a checkbox.',
  'Use radios for more than two options, and a checkbox to agree to terms.',
  'Name the setting briefly, not as a question: "Email updates", not "Do you want email updates?".',
  'Avoid double negatives: "Show my phone number", not "Hide my phone number".',
  'Confirm each change, like "Email updates turned on".',
  'If a toggle is disabled, say why next to it.'])
comp('input_group','Input group','Related fields under one question in a fieldset, such as first, middle and last name.','input-group','Forms',
 [('input_group_name','Name','The legend asks the question; each field marks itself as required or optional.',380)],
 [P('legend','String','The question. No asterisk on the legend.'),P('fields','List<Widget>','Usually `NdsTextInput`s.'),
  P('direction','Axis','vertical, or horizontal for short related parts. Keep names vertical.','vertical'),P('hint','String?','Help under the legend.')],
 ['Use it for an answer in parts under one question, such as first, middle and last name.',
  'Ask the question in the legend, like "What is your name?", and label each part.',
  'Mark optional parts on their own label, like "Middle name (optional)". No asterisk on the legend.',
  'Keep names stacked on every screen size: long names get cut off in a row.',
  'Errors name the part to fix: "Enter your last name", not "Name is invalid".',
  'Use the date input for dates, and separate fields for unrelated questions.'])
comp('date_input','Date input','Lets people enter a date by typing day, month and year.','date-input','Forms',
 [('date_input_default','Typed date','Press Continue with an impossible date, like 31 2 2000, to see the error.',260)],
 [P('legend','String','The question.'),P('hint','String?','An example date in the format you expect.'),
  P('errorText','String?','One message for the whole date.'),
  P('errorParts','Set<NdsDatePart>?','Which parts are wrong; only those turn red. All parts when null.'),
  P('onChanged','ValueChanged<NdsDateParts>?','`parts.date` is null until all three make a real date.'),
  P('initialValue','DateTime?','Pre-fills the parts.'),
  P('autofill','bool','Adds the birthday day, month and year autofill hints.','true'),
  P('month','–','The month box also accepts names, like "Mar" or "March".')],
 ['Use typed boxes for dates people know, like a date of birth. Don\'t use a calendar or dropdowns for those.',
  'Give an example in the hint: "For example, 27 3 2007".',
  'Validate on submit, not while people type, and don\'t move focus between the boxes for them.',
  'Show one message for the date, and mark only the parts at fault with `errorParts`.',
  'Say what to fix: "Enter your date of birth", "Date of birth must include a month".',
  'Check the date makes sense: "Date of birth must be a real date", "Date of birth must be in the past".',
  'For approximate dates, ask for the month and year only, or use a text input.'])
comp('file_upload','File upload','Lets people attach a file from their device.','file-upload','Forms',
 [('file_upload_default','Single file','The package draws the field; picking is up to your app.',200)],
 [P('label','String','Says what to upload.'),P('files','List<NdsUploadedFile>','Name and details of chosen files.'),
  P('onChoose','VoidCallback?','Open your picker here (file_selector, image_picker). Null disables.'),
  P('onRemove','ValueChanged<NdsUploadedFile>?','Shows a remove button per file.'),
  P('chooseLabel / changeLabel / removeLabel','String','Button labels before and after a file is chosen.','Choose file / Change file / Remove'),
  P('multiple','bool','Lists several files.','false'),P('hint','String?','File types and size limit.'),
  P('selectedAnnouncement','String Function(String name)?','Announced when a file is chosen.','"<name> selected"'),
  P('behaviour','–','After Remove, focus returns to Choose file.')],
 ['Use it when a service needs a document as evidence, like an ID or proof of address. Ask for one document per question.',
  'Say the file types and size limit in the hint: "PDF, JPG or PNG. Maximum 5MB."',
  "Don't use it for information people can type, like a reference number.",
  'Errors say what to do and name the allowed types: "The selected file must be a PDF, JPG or PNG".',
  'When a file is rejected, keep its name visible and say why.',
  'Name the file in remove labels, like "Remove national-id-card.pdf".'])
comp('error_summary','Error summary','Lists every error after a submit fails, each linking to its field.','error-summary','Forms',
 [('error_summary_form','In a form','Submit with empty fields. Focus moves to the summary; each link focuses its field. A valid submit shows the reference in an alert.',420)],
 [P('errors','List<NdsErrorItem>','Text and an `onTap` that focuses the field, in field order.'),
  P('title','String','Keep the default.','There is a problem'),
  P('focusNode','FocusNode?','Request focus after submit so screen readers announce it.')],
 ['Show it when a submit fails, listing every error as a link to its field, in field order.',
  'Show it at the top of the form. NDS pages differ: the error summary page puts it just above the submit button.',
  'Repeat each message on its field, in the same words.',
  'Start the page title with "Error: " while there are errors, like "Error: Contact us".',
  'Move focus to the summary after a failed submit, so screen readers announce it first.',
  'Keep the title "There is a problem". Avoid "Oops", "Sorry", "Please" and "Invalid".',
  "Don't use it for success messages, and don't check fields while people type."])
comp('alert','Alert','A message about the screen or form people are on.','alert','Feedback',
 [('alert_statuses','Statuses','Info, success, warning and error, each with an 8px strip.',420),
  ('alert_reference','With a reference','For the confirmation at the end of a service.',260)],
 [P('status','NdsStatus','info, success, warning or error.','info'),P('layout','NdsAlertLayout','standard or compact (8px padding).','standard'),
  P('title / message','String?','A short summary, then one or two sentences on what to do next.'),
  P('reference','String?','A reference number, shown large.'),P('links','List<NdsAlertLink>','Links listed under the message.'),
  P('action','Widget?','A button or link at the end.'),
  P('focusNode','FocusNode?','Lets the app move focus to the alert, for example after a failed submit.'),
  P('statusLabel','String?','The hidden status word read before the message, like "Error:". Defaults by status.')],
 ['Use an alert for a message about the screen people are on: a failed submit, a warning or a confirmation.',
  'Use a toast for brief feedback like "Saved", and a banner for site-wide notices.',
  'Say what happened and what to do next, in one or two plain sentences.',
  'Keep reference numbers in a success alert on the page, so people can note them down.',
  'Put one alert above the content it describes. Combine messages rather than stacking alerts.',
  'Use the same status for the same meaning across a service. The title and message carry the meaning, not colour.',
  'Error and warning alerts are announced as live regions.'])
comp('badge','Badge','A compact label for status, category or count.','badge','Feedback',
 [('badge_variants','Variants','Use the same variant for the same status everywhere.',120),
  ('badge_types','Icon, numeric and dismissible','Dismissible badges remove a filter.',120)],
 [P('label','String','One or two words, sentence case.'),P('variant','NdsBadgeVariant','neutral, info, success, warning or error.','neutral'),
  P('icon','NdsIconData?','Leading icon on standard badges.'),
  P('NdsBadge.numeric','constructor','`count` and `countLabel` (what it counts, for screen readers).'),
  P('NdsBadge.dismissible','constructor','`onRemove` and `removeLabel`, like "Remove Lagos filter".')],
 ['Use a badge to label a status or category, show a count, or show a filter people can remove.',
  "Don't use a badge for sentences or messages. Use an alert, toast or banner.",
  "Don't make a badge a button or link. Only dismissible badges, for filters, can be pressed.",
  'Keep labels to one or two words in sentence case, and use one word per status everywhere.',
  'Say the status in words. Never rely on colour alone.',
  'Say what a numeric badge counts, in nearby text and in `countLabel`.',
  'Name what the remove button removes: "Remove Lagos filter".'])
comp('banner','Banner','A full-width bar for site-wide announcements, or to mark an official government service.','banner','Feedback',
 [('banner_types','Official and site-wide','The official banner uses the shield in Naija Green.',220)],
 [P('NdsBanner.official','constructor','`officialText`, `knowText`, `onKnow`. Reads "An official website of the Federal Government of Nigeria", shortened to "Official government website" on phones.'),
  P('NdsBanner.siteWide','constructor','`message` (90 characters at most on mobile), `linkText`, `onLink`, `onDismiss`.'),
  P('officialTextShort','String','Shown on phones.','Official government website'),
  P('semanticLabel','String?','Names the banner region.','Official website / Site announcement')],
 ['Put the official banner at the very top of every screen of a government service, above the header. It can\'t be dismissed.',
  'Use a site-wide banner only for time-bound notices that affect more than one page, like planned maintenance.',
  'Say what and when: "Online services unavailable Saturday 8 November, 10pm to 2am."',
  'Aim for one line of about 45 characters, and 90 at most on phones.',
  'Include one link at most, named by where it goes. No buttons.',
  'Show one site-wide banner at a time, and remove it when it expires.',
  "Don't use a banner for marketing, cookie choices, or a problem on one page (use an alert)."])
comp('toast','Toast','A short, temporary message that confirms an action or reports a change.','toast','Feedback',
 [('toast_trigger','Showing a toast','`NdsToast.show` uses the host that `NdsApp` adds.',140),
  ('toast_static','States','Errors use a red disc with an exclamation.',360)],
 [P('NdsToast.show','static','`context`, `status`, `title`, `message`, `duration`. One toast at a time, at the top right; full width at the top on phones.'),
  P('status','NdsStatus','Sets the icon and colour.','info'),P('title','String?','A few words. Leave it out for one line.'),
  P('message','String','One or two sentences.'),
  P('duration','Duration','Info and success toasts close after it. Warnings and errors stay until dismissed.','5 seconds'),
  P('closeLabel','String','Accessible name of the close button.','Close notification'),
  P('statusLabel','String?','On `show`: the hidden status word read first, like "Error:". Defaults by status.')],
 ['Use a toast to confirm something people just did, like "Changes saved", or a failed action they can retry.',
  'Never put the only copy of important information in a toast. Keep reference numbers on the page, in an alert.',
  "Don't use toasts for form errors. Use an error summary and field errors.",
  'Say what happened in plain words: "Changes saved", not "Success!".',
  'For errors, say what to do next. Don\'t show codes like "Error 500".',
  'Show one toast at a time. Combine events that happen together into one message.'])
comp('modal','Modal','A panel over a dimmed screen for one focused task: a decision people must make, or a notice they must see.','modal','Feedback',
 [('modal_dialog','Dialog','`showNdsModal` returns whatever the modal pops with.',140),
  ('modal_alert','Alert, and the panel inline','The panel can also sit inline, as on the right.',320)],
 [P('type','NdsModalType','dialog (decision) or alert (notice).','dialog'),P('title','String?','Names the modal.'),
  P('semanticLabel','String?','Names it when there is no visible title.'),P('message / content','String? / Widget?','Body.'),
  P('confirmLabel','String','The main action, like "Submit". Never "OK".','Agree'),
  P('cancelLabel / showCancel','String / bool','Secondary action on dialogs.','Disagree / true'),
  P('onConfirm / onCancel / onClose','VoidCallback?','Actions. Escape always closes the modal and calls `onClose`.'),
  P('dismissible','bool','On `showNdsModal`: whether a tap on the scrim closes it.','false')],
 ['Use a modal only when people must deal with something before going on: a decision or a notice.',
  "Don't use it for feedback (use a toast), marketing, surveys or sign-ups.",
  'Keep it short. Move long forms and content that scrolls to a screen of their own.',
  "Don't open a modal from another modal.",
  'Title it with the point, in sentence case: one message per modal.',
  'Name the actions, like "Submit" and "Cancel". Never "OK".',
  "Escape and Cancel never confirm. Dialogs don't close on a scrim tap."])
comp('breadcrumb','Breadcrumb','Shows where a screen sits, so people can go back up a level.','breadcrumb','Navigation',
 [('breadcrumb_default','Trail, collapsed and parent','Trails over four steps collapse; tap the ellipsis to expand. On phones the default shows one ‹ Parent link.',220)],
 [P('items','List<NdsCrumb>','From Home to the parent, in order.'),P('current','String','The screen people are on. Not a link.'),
  P('mobile','NdsBreadcrumbMobile','parent or trail on small screens.','parent'),P('collapse','bool','Collapse long trails.','true'),
  P('keyboard','–','After the ellipsis expands the trail, focus moves to the first revealed level.')],
 ['Use a breadcrumb on sites more than two levels deep. Put it under the header, above the page heading.',
  "Don't use it on the home page or for steps in a form. Use a back link there.",
  'Call the first link "Home", and use each page\'s title as its link text.',
  'Never cut a title short with "…". The ellipsis only stands for hidden levels.',
  'Show the same trail however people arrived. If a page sits in two places, pick the main one.',
  'On phones, name the parent: "‹ Births and deaths", not "‹ Back".'])
comp('pagination','Pagination','Moves through a long list split into pages.','pagination','Navigation',
 [('pagination_numbered','Numbered','The current page is filled. Labels hide on phones.',120),
  ('pagination_prev_next','Previous and next','"Page 1 of 4" between the links.',120)],
 [P('currentPage','int','From 1 to `totalPages`.'),P('totalPages','int','Hide pagination when there is one page.'),
  P('onPageChanged','ValueChanged<int>','Called with the new page.'),P('type','NdsPaginationType','numbered or prevNext.','numbered'),
  P('behaviour','–',"Every number shows up to 7 pages on wide screens; an ellipsis stands for two or more pages. Previous and Next are hidden, not disabled, at the ends, and can't be focused.")],
 ['Use pagination for lists of more than about 20 items, such as search results or publications.',
  "Don't use it for form steps. Use Continue and Back.",
  'Put it after the list, left-aligned, with one pager per list.',
  'Show the range above the list, like "Showing 61–70 of 196 results".',
  'Use "Previous" and "Next", not "Back", "Older" or bare arrows.',
  'After a page change, move focus to the result count or list heading, and put the page number in the title.'])
comp('tabs','Tabs','Splits related content on one screen into panels people switch between.','tabs','Navigation',
 [('tabs_default','Default','The 4px bar, not the colour, shows the open tab. Arrow keys move between tabs.',240)],
 [P('tabs','List<NdsTab>','2 to 5 tabs, each a `label` and `content`.'),P('initialIndex / index','int','Uncontrolled or controlled selection.','0'),
  P('onChanged','ValueChanged<int>?','Called when a tab opens.'),P('semanticLabel','String?','Says what the tabs are about.'),
  P('keyboard','–','Only the open tab is a Tab stop. Arrow keys, Home and End move between tabs and open them.')],
 ['Use tabs for 2 to 5 related panels that people need one at a time.',
  "Don't use tabs for content read in order, steps in a process, or moving between screens.",
  'Keep labels to one or two words, of the same kind throughout.',
  'Start each panel with a heading that repeats its label.',
  "Keep tabs on one row. Don't wrap or nest them.",
  'Put icons beside labels, never instead of them.',
  'Say what the tabs are about in `semanticLabel`.'])
comp('stepper','Stepper','Shows how many steps a task has, where someone is, and what is left.','stepper','Navigation',
 [('stepper_layouts','Inline, stacked and compact','Use compact for progress on phones.',420),
  ('stepper_vertical','Explainer','Leave `currentStep` null to explain a process ("How it works").',380)],
 [P('steps','List<NdsStep>','Three to five steps; `description` shows in stacked and vertical.'),
  P('currentStep','int?','Zero-based. Earlier steps show as done.'),
  P('layout','NdsStepperLayout','inline, stacked, vertical or compact.','inline'),P('semanticLabel','String','Like "Progress" or "How it works".','Progress')],
 ['Use a stepper for a task split across 3 to 5 screens, or for a short "How it works" explainer.',
  "Don't use it for one-page forms or more than 5 steps. Group the steps or split the task.",
  'Name the step, not the action: "Your organisation", not "Enter details".',
  'Use the same words for the step label and the screen heading. Keep inline labels to 1 to 3 words.',
  'Put it above the heading, in the same place on every step. Use compact on phones.',
  "Don't make steps links. People move with Continue and Back.",
  'Include the step in the page title, like "Your organisation – Step 2 of 3".'])
comp('accordion','Accordion','Headers that each open and close a panel of related content.','accordion','Content',
 [('accordion_group','Group','Panels open and close independently.',300)],
 [P('title','String','Says what is inside, as a question or short phrase.'),P('content / child','String? / Widget?','The panel.'),
  P('initiallyOpen','bool','Start open.','false'),P('open / onChanged','bool? / ValueChanged<bool>?','Controlled mode.'),
  P('semantics','–','Each header is announced as a heading and a button, with its expanded state.')],
 ['Use an accordion for short, parallel sections people scan, such as FAQs, or details most people can skip.',
  "Don't hide content everyone needs, like terms or deadlines. Use headings instead.",
  'Use tabs for views of equal weight, and headings for steps done in order.',
  'Keep titles short and in sentence case, with the keywords first.',
  'Keep panels short and link out for long content.',
  'Leave out instructions like "Click to expand".',
  "Don't close other panels when one opens."])
comp('card','Card','One self-contained item, such as a news story, a service or a report.','card','Content',
 [('card_default','Clickable and static','Clickable cards are one link named by the title. Static cards may carry actions.',260),
  ('card_media','With media','Side-by-side from 640px; full-bleed for grids.',560)],
 [P('title / body / caption','String?','Caption is one line, like the date.'),P('onPressed','VoidCallback?','Makes the whole card a link.'),
  P('media','Widget?','Cropped to `mediaAspectRatio` (default 4:3).'),P('horizontal','bool','Media at the side on wide layouts.','false'),
  P('size','NdsCardSize','small or large.','small'),P('padding','NdsCardPadding','padded or fullBleed.','padded'),
  P('actions','List<Widget>','Static cards only: one link, or one or two buttons.')],
 ['Use a card for one self-contained item with a title and a short summary, often in a set people scan.',
  'Use a table for lists people compare or sort, an alert for urgent messages, and a person card for people.',
  'Make the title say what the item is. Avoid "Learn more" or "Click here".',
  'Keep the body to one or two sentences and the caption to one short line, like a date.',
  "Don't put buttons or links inside a clickable card. The whole card is one link, named by its title.",
  'Give images a description, or mark them as decorative.',
  'Keep the parts and their order the same across a set.'])
comp('key_figures','Key figures','A row of numbers with short labels that shows results at a glance.','key-figures','Content',
 [('key_figures_default','Default','Numbers count up once; reduced motion shows them at once. Figures stack when they don\'t fit side by side, and a number never breaks across lines.',260)],
 [P('figures','List<NdsKeyFigure>','Value and label pairs.'),P('source','String?','Where the figures come from, and the date.'),
  P('alignStart','bool','Left-aligned, for cards.','false'),P('divider','bool','Lines between figures.','true'),P('countUp','bool','Animate numbers.','true')],
 ['Use key figures for headline results with a clear source and date, usually three in a row.',
  "Don't show more than four figures in a row, or figures without a source.",
  'Use exact figures, like 1,748, not "over 1,700".',
  'Show the unit in the number or the label, and say briefly what it counts.',
  'Show results, not targets.',
  'Give the source and date in `source`.'])
comp('data_table','Data table','Rows and columns people read and compare, like published figures or office details.','data-table','Content',
 [('data_table_sortable','Sortable','Sortable headers are buttons. Units go in the header. Narrow screens scroll sideways.',360)],
 [P('caption','String','Says what the table shows, and when.'),P('columns','List<NdsTableColumn<T>>','Label, `cell`, optional `sortKey`, `numeric`, `flex`.'),
  P('rows','List<T>','Your data.'),P('initialSortColumn','int?','Start sorted on a useful column.'),
  P('behaviour','–','Sorting is stable and announced politely, like "Sorted by Wait, ascending". The first column is emphasised as the row header.')],
 ["Use a table for figures people read and compare. Don't use it for layout or for one value per item.",
  'Write a caption that says what the table shows, and when.',
  'Put units in the header, like "Average wait (days)", not in every cell.',
  'Never leave a cell blank or use a dash or 0 for a missing value. Write "Not available" and say why.',
  'Name the row in link text, like "Form A for Lagos", not just "Download".',
  'Give the source and date.',
  'Right-align numbers and use tabular figures so digits line up.'])

# Site chrome, added from the NDS header, footer, lockup, language-switcher,
# cookie-banner, contact-block, video-embed specs; form field has no spec file.
comp('form_field','Form field','The parts around every question: a label, an optional hint, an error message after a failed submit, and a legend for groups.',None,'Forms',
 [('form_field_parts','Label, hint and error','Every field component builds these parts. The error takes the hint\'s place, below the control.',360),
  ('form_field_custom','Your own control, and a legend','`NdsFieldLayout` puts the parts around any control. Groups ask their question in a legend.',420)],
 [P('NdsFieldLayout','widget','`label`, `hint`, `error`, `required`, `optional`, `enabled` around a `control`.'),
  P('NdsFieldLabel','widget','The label, with a red asterisk for `required` or "(optional)".'),
  P('NdsFieldHint','widget','Help most people need: a format, where to find a number, or why we ask.'),
  P('NdsFieldError','widget','What went wrong and how to fix it, shown only after a submit fails.'),
  P('semantics','–',"The hint and the error are part of the field's screen-reader description, and the field is marked invalid. The error replaces the hint on screen.")],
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
  P('NdsCookieBannerLayer','widget','`child`, `banner` (null once people choose) and `placement`: bottomRight or bottomLeft.'),
  P('onDecidedFocus','FocusNode?','On the layer: where focus goes after a choice. Defaults to the page.'),
  P('focus order','–','The banner comes before the page in the Tab order, though it is drawn on top.')],
 ['Use it only when the service stores non-essential cookies, like analytics. Otherwise link the policy from the footer.',
  'Store nothing optional until people accept. Using or scrolling the site is not consent.',
  'Make rejecting as easy as accepting: both choices on the first layer, with equal weight.',
  'Say what is stored and why, in plain words. Keep the title to one line and the message to two or three sentences.',
  "Don't cover the task people are doing, and don't move focus when the banner appears.",
  'Let people change their mind with a Cookie settings link in the footer.'])
comp('language_switcher','Language switcher','Lets people move to another language version. The trigger shows the current language; the menu lists every language on offer.','language-switcher','Navigation',
 [('language_switcher_default','Default','The menu opens 4px under the trigger, right edges aligned. Escape closes it.',260)],
 [P('languages','List<NdsLanguage>','`code` (BCP 47) and `name`, written in that language.'),
  P('current','String','The code of the language on screen.'),
  P('onChanged','ValueChanged<NdsLanguage>?','Null disables the switcher.'),
  P('menuHeader','String?','Optional header above the list. NDS shows none by default.'),
  P('mobile','bool?','44px trigger for touch. Null follows the screen size.')],
 ['Use it on every screen of a service offered in two or more languages. Leave it out otherwise.',
  'Put it in `NdsHeader.tools`. NDS places it at the right of the masthead pre-header.',
  "Use one switcher only. Don't add another in the page body or footer.",
  'Name each language in its own language and spelling: Hausa, Igbo, Yorùbá.',
  'List English first, then the rest in alphabetical order of their own names, the same on every screen.',
  "Don't use flags or codes like EN or HA.",
  "Don't use it to choose the language of form answers or downloads. Use a select or radios."])
comp('contact_block','Contact block','The organisation\'s email, phone, address and opening hours in one block, for a contact page or a footer.','contact-block','Content',
 [('contact_block_full','Full','Row labels and large links. Several offices list one entry per region, under "Visiting addresses".',420),
  ('contact_block_compact','Compact','Labels for screen readers only, smaller text and medium links, for sidebars.',220)],
 [P('items','List<NdsContactItem>','Use `.email`, `.phone`, `.address` and `.hours`, or the main constructor with an icon.'),
  P('heading','String?','Use the right level for the page. Null leaves it out.','Contact us'),
  P('type','NdsContactBlockType','full or compact.','full')],
 ['Use the full block on contact and service pages, and the compact one in sidebars and footers.',
  "Give the office's general enquiry details, not a named person's.",
  'List up to 3 numbers or offices under one label. Link to a page for more.',
  'Label addresses by purpose, like "Visiting addresses".',
  'Group phone digits, like 0800 123 4567, and say if a number is toll free.',
  'Write hours in words: "Monday to Friday, 8am to 4pm". Put closed days on their own line.',
  'Make phone numbers and email addresses the link text, opening the dialler or mail app.'])
comp('video_embed','Video embed','A 16:9 video with a title and an optional one-line description.','video-embed','Content',
 [('video_embed_default','Default','Only the poster loads with the screen. Press play to swap in the player.',420)],
 [P('title','String','Names the video and the player.'),
  P('description','String?','One line on what the video shows.'),
  P('poster / onPlay','Widget? / VoidCallback?','The poster with a play button over it.'),
  P('player','Widget?','Your player, such as `package:video_player`, with captions.'),
  P('onTranscript','VoidCallback?','Shows a transcript link, for videos with speech.')],
 ['Use video for processes people need to see, short public addresses, or showing a place.',
  "Don't use it for simple instructions, decoration or live streams. Think of data costs on slow connections.",
  'Title it with what the video shows, not "Video 1". The title also names the player.',
  "Caption speech, and offer a transcript when captions don't cover everything.",
  "Load the player only when people press play. Don't autoplay.",
  'Keep the description to one line.'])
comp('lockup','Lockup','The coat of arms or the organisation\'s logo with its name, linking home. It sits at the left of the header.','lockup','Layout',
 [('lockup_types','Types','The type comes from the site\'s setup. These use stand-ins: pass the approved artwork.',520),
  ('lockup_mobile','Mobile','Smaller marks, and the name wraps within 249px.',120)],
 [P('type','NdsLockupType','ministry, agency, logoWithName, sealName or governmentService.'),
  P('name','String','The full official name. Leave "Federal Ministry of" out for ministries.'),
  P('coatOfArms / logo / seal','Widget?','The approved artwork, such as `Image.asset`. The package ships none.'),
  P('onPressed','VoidCallback?','Goes to the home page.'),
  P('prefix','String','Shown above ministry names.','Federal Ministry of'),
  P('mobile','bool?','Mobile sizes. Null follows the screen size.'),
  P('onPressed null','–','Without `onPressed` the lockup is plain labelled content, not a link.')],
 ['Use it in the header and at the top of the footer, as one link home. Not in page content, heroes or cards.',
  'Use the approved coat of arms only, never redrawn, recoloured or animated. See Foundations, Coat of arms.',
  'Write the full official name, not an acronym. Leave "Federal Ministry of" out for ministries.',
  "Don't add taglines or slogans. They belong in page content.",
  'The arms and seal are decorative here: the name beside them is read out. A logo is labelled with the full name.'])
comp('header','Header','The site masthead: lockup, optional search, primary navigation and an optional ReportGov button.','header','Layout',
 [('header_desktop','Desktop','Sections with links open a submenu: a list, or rich links with descriptions.',300),
  ('header_mobile','Mobile','Menu opens the navigation under the header; sections drill down to their links.',300),
  ('header_loading','Loading','Grey placeholders while the identity and menu load.',220)],
 [P('lockup','Widget','Usually an `NdsLockup`.'),
  P('navigation','List<NdsNavItem>','`label`, `onPressed` or `links`, `current`, `subMenuType`, `subMenuHeading`. Descriptions on rich submenu links go beyond the NDS spec.'),
  P('onSearch','ValueChanged<String>?','Shows search: a field on desktop, a button on phones.'),
  P('onReportGov','VoidCallback?','Shows the red ReportGov button.'),
  P('tools','List<Widget>','Extra controls, such as `NdsLanguageSwitcher`.'),
  P('device','NdsDevice?','Desktop or mobile layout. Null uses mobile on phones.'),
  P('mobileMenu','NdsHeaderMobileMenu','drillDown or dropdown.','drillDown'),
  P('loading','bool','Shows placeholders.','false'),
  P('brandRule','bool','A Naija Green rule under the header. The NDS 1.2.0 stylesheet hides it.','false'),
  P('backSemanticLabel','String Function(String section)?','Names the mobile Back row for screen readers, like "Back from Services".'),
  P('keyboard','–','Escape closes menus and returns focus to their button. Drilling in focuses Back; going back focuses the section.')],
 ['Use one header on every screen, under the official banner, the same everywhere.',
  'Keep top-level sections to about five to seven, in the same order, with Home first and Contact last.',
  'Use 1 to 3 everyday words per label, matching the page heading. Avoid "Other" and "Resources".',
  'Mark the section people are in with `current`.',
  "Submenus open on tap or Enter, not hover, and can't have submenus of their own.",
  'Pick one mobile menu style per site.',
  "Don't change the header colours, or add images, adverts or a second menu to it."])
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
  P('maxWidth','double?','Caps the content width. Null uses the full width.'),
  P('NdsFooterLink.isButton','bool','Announce the entry as a button, as for "Cookie settings".','false'),
  P('semanticLabel','String','Names the footer.','Site footer')],
 ['Use one footer at the bottom of every screen, with one layout per site.',
  'Always include the legal links, in the standard order, and the copyright line.',
  'Use plain group names like "Services", "About us" or "News and media".',
  "Give general enquiry details, not a person's, so they stay valid when staff change.",
  "Link only to the organisation's own social accounts, each named in text.",
  'Make Cookie settings reopen the cookie banner.',
  "Don't copy the whole menu into the footer."])
comp('faq','FAQ','Common questions and short answers, optionally grouped by topic tabs.','faq','Patterns',
 [('faq_tabs','With topic tabs','Each topic is a tab; each question is an accordion.',480),
  ('faq_list','Without tabs','For a short list on one topic.',300)],
 [P('title','String','The section heading.','Frequently asked questions'),
  P('body','String?','A short intro under the heading.'),
  P('topics','List<NdsFaqTopic>','Topic tabs, each with its questions.'),
  P('items','List<NdsFaqItem>','Questions without tabs. Each has a `question` and an `answer` or `child`.'),
  P('NdsFaqItem.initiallyOpen','bool','Starts that answer open.','false')],
 ['Use it for questions people really ask, near the end of a service page, after the main content.',
  "Don't put what people need before they start in an FAQ. Put it on the page.",
  'Write questions the way people ask them, not in internal jargon.',
  'Answer in the first sentence, then add detail or a link to the full guidance.',
  'Keep to about 4 to 8 questions. Use topic tabs for longer lists.',
  "Don't open every answer by default."])
comp('meet_the_leadership','Meet the leadership','Introduces an organisation\'s leaders: a short preview on the home page, or everyone with a search in About.','meet-the-leadership','Patterns',
 [('leadership_preview','Preview','Up to four people and a View all leadership button.',480),
  ('leadership_all','View all','Everyone, with a search by name or role. Try a name that isn\'t there.',640)],
 [P('title','String','The section heading.'),
  P('people','List<NdsPersonCard>','In protocol order. Each has `name`, `role`, `photo`, `badgeLabel` and `onPressed`.'),
  P('view','NdsLeadershipView','preview or all.','preview'),
  P('lead','String?','One sentence of about 80 characters.'),
  P('onViewAll','VoidCallback?','Opens the full list, in the preview.'),
  P('viewAllLabel','String','The preview button.','View all leadership'),
  P('NdsPersonCard semantics','–','Each card is announced by name, with the role as its hint.')],
 ['Show 3 or 4 senior leaders in the preview, with a button to everyone.',
  'List people in protocol order, never alphabetically.',
  'Title it "Meet the leadership" or the name of the group, like a board.',
  'Write full names with titles, and roles in plain words: "Director, Public Health", not "DPH".',
  'Use head-and-shoulders photos, cropped the same way for everyone.',
  "Don't add carousels, pagination or \"Show more\". View all lists everyone.",
  'When a search finds no one, repeat the search and suggest searching by role.'])
comp('office_location','Office location','The written address beside a map, with a directions link. The map supports the address; it never replaces it.','map-embed','Patterns',
 [('office_location_default','Default','Details on the left on wide screens; the map comes first on phones.',480),
  ('office_location_states','Static, loading and unavailable','When the map can\'t load, the frame points people to the address and the link.',1200)],
 [P('NdsOfficeLocation','widget','`contact` (usually `NdsContactBlock`) and `map` (usually `NdsMapEmbed`).'),
  P('NdsMapEmbed.title','String','Names the place, like "Map showing the ministry, Abuja".'),
  P('NdsMapEmbed.state','NdsMapEmbedState','interactive, static, loading or unavailable.','interactive'),
  P('NdsMapEmbed.map','Widget?','Your map widget or image, with one marker centred on the office.'),
  P('NdsMapEmbed.onDirections','VoidCallback?','Opens directions in a maps app.'),
  P('NdsMapEmbed.directionsSemanticLabel','String','Read after the directions link.',' (opens in your maps app)'),
  P('map focus','–','The interactive map is kept out of the Tab order.')],
 ['Use it for places people visit, like an office or clinic. Always show the written address.',
  "Don't use a map instead of the address, for many locations, or in the footer.",
  'Name the place in the map title, like "Map showing the ministry, Abuja".',
  'Name the directions link by where it goes, like "Get directions in Google Maps", and say if it opens another app.',
  "Don't restyle the provider's map, controls or marker.",
  'Show the unavailable state when map cookies are declined or the map fails to load.'])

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
