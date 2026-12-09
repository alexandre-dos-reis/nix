{
  config,
  pkgs,
  ...
}: let
  user = import ../user.nix;
in {
  programs.himalaya.enable = true;
  # Local copy of the mailbox in ~/Maildir, synced both ways every 5 minutes.
  programs.mbsync.enable = true;
  services.mbsync.enable = true;
  # Index the copy after each sync: vimail lists and searches through notmuch.
  # Its default maildir.synchronize_flags turns read/starred tags into Maildir flags.
  programs.notmuch.enable = true;
  services.mbsync.postExec = "${config.programs.notmuch.package}/bin/notmuch new";

  accounts.email.accounts.gmail = {
    primary = true;
    flavor = "gmail.com"; # sets the IMAP/SMTP hosts and ports
    address = user.email;
    realName = user.fullname;
    # Gmail app password in the GNOME keyring: secret-tool store --label=himalaya service himalaya account gmail
    passwordCommand = "${pkgs.libsecret}/bin/secret-tool lookup service himalaya account gmail";
    imap.authentication = "plain";
    smtp.authentication = "plain";
    # Gmail names its folders in the account's language (French here).
    folders = {
      inbox = "INBOX"; # the local inbox folder, ~/Maildir/gmail/INBOX
      sent = "[Gmail]/Messages envoyés";
      drafts = "[Gmail]/Brouillons";
      trash = "[Gmail]/Corbeille";
    };

    mbsync = {
      enable = true;
      create = "maildir";
      expunge = "both"; # deletions made locally reach Gmail
      # "All mail" and "Important" only repeat messages already in the other folders.
      # Trash: Gmail empties it after 30 days, no need to download it.
      patterns = ["*" "![Gmail]/Tous les messages" "![Gmail]/Important" "![Gmail]/Corbeille"];
    };

    notmuch.enable = true;
    himalaya.enable = true;
    # himalaya prefers the Maildir over IMAP when both are set; SMTP still sends.
    himalaya.settings.maildir.root = config.accounts.email.accounts.gmail.maildir.absPath;
  };
}
